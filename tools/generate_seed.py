"""One-off migration tool: turns the hard-coded v1 Dart data into SQL.

HealthFinder v1 kept 69 doctors and 64 hospitals in Dart lists inside the
app. This script parses those files once and writes

  backend/database/seeds/001_directory.sql   doctors, schedules, hospitals
  backend/src/Directory/Catalog.php          allowed division/district/
                                             speciality codes

After the move the database is the single source of truth and the Dart lists
are deleted, so run this script against the v1 baseline commit:

  git show 0e99091:app/lib/data/doctors_list.dart  > /tmp/doctors_list.dart
  python tools/generate_seed.py --data-dir /tmp
"""
from __future__ import annotations

import argparse
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WEEKDAYS = {"Monday": 1, "Tuesday": 2, "Wednesday": 3, "Thursday": 4,
            "Friday": 5, "Saturday": 6, "Sunday": 7}  # ISO-8601, PHP date('N')
STR = r"(?:'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\")"


def field(block: str, name: str) -> str | None:
    m = re.search(rf"\b{name}:\s*{STR}", block)
    if not m:
        return None
    return (m.group(1) if m.group(1) is not None else m.group(2)).replace("\\'", "'")


def enum_field(block: str, name: str) -> str:
    m = re.search(rf"\b{name}:\s*\w+\.(\w+)", block)
    if not m:
        raise ValueError(f"missing {name} in block:\n{block}")
    return m.group(1)


def to_time(text: str) -> str:
    m = re.fullmatch(r"(\d{1,2})(?::(\d{2}))?\s*(AM|PM)", text.strip())
    if not m:
        raise ValueError(f"bad time {text!r}")
    hour, minute, ampm = int(m.group(1)), int(m.group(2) or 0), m.group(3)
    if ampm == "PM" and hour != 12:
        hour += 12
    if ampm == "AM" and hour == 12:
        hour = 0
    return f"{hour:02d}:{minute:02d}:00"


def schedules(chamber: str) -> list[tuple[int, str, str]]:
    rows = []
    for line in chamber.splitlines():
        m = re.match(r"\s*(Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday):\s*(.+)", line)
        if not m or m.group(2).strip().lower() == "closed":
            continue
        start, end = re.split(r"\s*[–-]\s*", m.group(2).strip())
        rows.append((WEEKDAYS[m.group(1)], to_time(start), to_time(end)))
    return rows


def fee_for(degrees: str, speciality: str) -> int:
    """Consultation fee in whole taka (v1 had no fees; this is a documented rule)."""
    postgraduate = bool(re.search(r"\b(FCPS|MD|MS|FRCS|MRCP)\b", degrees))
    senior = speciality in {"cardiologist", "neurologist", "neurosurgeon", "oncologist"}
    if postgraduate and senior:
        return 1000
    return 800 if postgraduate else 500


def q(value: str | None) -> str:
    if value is None:
        return "NULL"
    return "'" + value.replace("\\", "\\\\").replace("'", "''") + "'"


def parse_doctors(text: str) -> list[dict]:
    doctors = []
    for block in text.split("Doctor(")[1:]:
        chamber = re.search(r"chamberDetails:\s*'''(.*?)'''", block, re.S)
        speciality = enum_field(block, "speciality")
        degrees = field(block, "degrees") or ""
        doctors.append({
            "id": field(block, "id"), "name": field(block, "name"),
            "division": enum_field(block, "division"), "district": enum_field(block, "district"),
            "speciality": speciality, "contact": field(block, "contact"), "degrees": degrees,
            "chamber": chamber.group(1).strip() if chamber else "",
            "fee": fee_for(degrees, speciality),
        })
    return doctors


def renumber_duplicates(records: list[dict], kind: str) -> list[dict]:
    """v1 reused ids (two different 'B001'...'B006' doctors). The app never used
    ids as keys, but a primary key would silently merge them, so later
    duplicates get the next free number with the same prefix."""
    seen: set[str] = {r["id"] for r in records}
    used: set[str] = set()
    for r in records:
        if r["id"] in used:
            prefix, num = re.fullmatch(r"([A-Z]+)(\d+)", r["id"]).groups()
            n = int(num)
            while f"{prefix}{n:0{len(num)}d}" in seen:
                n += 1
            new_id = f"{prefix}{n:0{len(num)}d}"
            print(f"  duplicate {kind} id {r['id']} ({r['name']}) -> {new_id}")
            seen.add(new_id)
            r["id"] = new_id
        used.add(r["id"])
    return records


def parse_hospitals(text: str) -> list[dict]:
    hospitals = []
    for block in text.split("Hospital(")[1:]:
        hospitals.append({
            "id": field(block, "id"), "name": field(block, "name"),
            "division": enum_field(block, "division"), "district": enum_field(block, "district"),
            "address": field(block, "address"), "contact": field(block, "contact"),
            "email": field(block, "email"), "website": field(block, "website"),
        })
    return hospitals


def parse_catalog(text: str) -> tuple[dict[str, list[str]], list[str]]:
    spec_body = re.search(r"enum DoctorSpeciality\s*\{(.*?)\}", text, re.S).group(1)
    specialities = re.findall(r"\b([a-z_]+)\b", spec_body)
    map_body = re.search(r"divisionDistrictMap\s*=\s*\{(.*)\};", text, re.S).group(1)
    divisions = {}
    for div, districts in re.findall(r"Divisions\.(\w+):\s*\[(.*?)\]", map_body, re.S):
        divisions[div] = re.findall(r"Districts\.(\w+)", districts)
    return divisions, specialities


def write_seed(doctors: list[dict], hospitals: list[dict], out: Path) -> None:
    lines = ["-- Generated by tools/generate_seed.py from the HealthFinder v1 Dart lists.",
             f"-- {len(doctors)} doctors, {len(hospitals)} hospitals. Safe to run twice.", ""]
    for d in doctors:
        lines.append(
            "INSERT INTO doctors (id, name, division, district, speciality, contact, degrees, "
            "chamber_details, consultation_fee, daily_capacity) VALUES ("
            + ", ".join([q(d["id"]), q(d["name"]), q(d["division"]), q(d["district"]),
                         q(d["speciality"]), q(d["contact"]), q(d["degrees"]), q(d["chamber"]),
                         str(d["fee"]), "20"])
            + ") ON DUPLICATE KEY UPDATE name = VALUES(name), chamber_details = VALUES(chamber_details);")
        for day, start, end in schedules(d["chamber"]):
            lines.append(
                f"INSERT INTO doctor_schedules (doctor_id, weekday, start_time, end_time) VALUES "
                f"({q(d['id'])}, {day}, '{start}', '{end}') ON DUPLICATE KEY UPDATE "
                f"start_time = VALUES(start_time), end_time = VALUES(end_time);")
    lines.append("")
    for h in hospitals:
        lines.append(
            "INSERT INTO hospitals (id, name, division, district, address, contact, email, website) VALUES ("
            + ", ".join(q(h[k]) for k in ("id", "name", "division", "district", "address", "contact",
                                         "email", "website"))
            + ") ON DUPLICATE KEY UPDATE name = VALUES(name);")
    out.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")


def write_catalog(divisions: dict[str, list[str]], specialities: list[str], out: Path) -> None:
    div_lines = "\n".join(f"        '{d}' => [{', '.join(repr(x) for x in ds)}],"
                          for d, ds in divisions.items())
    spec_lines = "\n".join(f"        '{s}'," for s in specialities)
    out.write_text(f"""<?php

declare(strict_types=1);

namespace HealthFinder\\Directory;

/**
 * Allowed location and speciality codes (generated by tools/generate_seed.py
 * from the v1 app so client and server use the same codes).
 */
final class Catalog
{{
    /** @var array<string, list<string>> division => districts */
    public const DIVISIONS = [
{div_lines}
    ];

    /** @var list<string> */
    public const SPECIALITIES = [
{spec_lines}
    ];

    public static function isDivision(string $code): bool
    {{
        return isset(self::DIVISIONS[$code]);
    }}

    public static function isDistrict(string $code, ?string $division = null): bool
    {{
        if ($division !== null) {{
            return in_array($code, self::DIVISIONS[$division] ?? [], true);
        }}
        foreach (self::DIVISIONS as $districts) {{
            if (in_array($code, $districts, true)) {{
                return true;
            }}
        }}

        return false;
    }}

    public static function isSpeciality(string $code): bool
    {{
        return in_array($code, self::SPECIALITIES, true);
    }}
}}
""", encoding="utf-8", newline="\n")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--data-dir", type=Path, default=ROOT / "app/lib/data")
    args = ap.parse_args()
    doctors = renumber_duplicates(
        parse_doctors((args.data_dir / "doctors_list.dart").read_text(encoding="utf-8")), "doctor")
    hospitals = renumber_duplicates(
        parse_hospitals((args.data_dir / "hospitals_list.dart").read_text(encoding="utf-8")), "hospital")
    divisions, specialities = parse_catalog((args.data_dir / "dropdown_menu_data.dart").read_text(encoding="utf-8"))
    write_seed(doctors, hospitals, ROOT / "backend/database/seeds/001_directory.sql")
    write_catalog(divisions, specialities, ROOT / "backend/src/Directory/Catalog.php")
    n_sched = sum(len(schedules(d["chamber"])) for d in doctors)
    print(f"doctors={len(doctors)} schedules={n_sched} hospitals={len(hospitals)} "
          f"divisions={len(divisions)} specialities={len(specialities)}")


if __name__ == "__main__":
    main()
