#!/usr/bin/env python3
"""Checks the configuration contracts shared by the app and widget."""

from pathlib import Path
import plistlib
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return (ROOT / path).read_text()


class PrayerConfigurationTests(unittest.TestCase):
    def test_widget_group_and_location_keys_match(self):
        group = "group.com.reyber.Deen"
        for path in ("Deen.entitlements", "DeenWidget.entitlements"):
            with (ROOT / path).open("rb") as file:
                self.assertEqual(plistlib.load(file)["com.apple.security.application-groups"], [group])
        app = read("Deen+/Managers/LocationManager.swift")
        widget = read("DeenWidget/PrayerTimesWidget.swift")
        for value in (group, "cached_location_lat", "cached_location_lon", "cached_location_city"):
            self.assertIn(value, app)
            self.assertIn(value, widget)
        project = read("Deen+.xcodeproj/project.pbxproj")
        self.assertEqual(project.count("CODE_SIGN_ENTITLEMENTS = Deen.entitlements;"), 2)
        self.assertEqual(project.count("CODE_SIGN_ENTITLEMENTS = DeenWidget.entitlements;"), 2)

    def test_settings_use_manager_persistence_and_supported_methods(self):
        view = read("Deen+/Views/SettingsView.swift")
        manager = read("Deen+/Managers/PrayerManager.swift")
        engine = read("Deen+/Managers/PrayTimes.swift")
        self.assertIn("$prayerManager.autoDetectSettings", view)
        self.assertIn("prayerManager.calculationMethod = $0", view)
        self.assertIn("prayerManager.juristicMethod = $0", view)
        self.assertIn("PrayTimes.availableMethodKeys", view)
        for key in ("prayer_auto_detect_settings", "prayer_calc_method", "prayer_juristic_method"):
            self.assertIn(key, manager)
        keys = re.findall(r'\("([^"]+)", "[^"]+"\)', engine.split("static let availableMethodKeys:", 1)[1].split("    ]", 1)[0])
        self.assertEqual(len(keys), len(set(keys)))
        self.assertTrue({"ISNA", "MWL", "Tehran"} <= set(keys))

    def test_notifications_do_not_schedule_full_adhan(self):
        manager = read("Deen+/Managers/NotificationManager.swift")
        self.assertNotRegex(manager, r'UNNotificationSoundName\("adhan\.caf"\)')
        self.assertIn('return "adhan.caf"', manager)
        self.assertIn('UNNotificationSoundName("adhan_takbeer.caf")', manager)

    def test_widget_reads_active_calculation_settings(self):
        manager = read("Deen+/Managers/PrayerManager.swift")
        widget = read("DeenWidget/PrayerTimesWidget.swift")
        self.assertGreaterEqual(manager.count("shareWidgetSettings()"), 5)
        for value in ("prayer_widget_settings", '"method"', '"juristic"', '"highLats"'):
            self.assertIn(value, manager)
            self.assertIn(value, widget)
        self.assertIn("PrayTimes(method: method, juristic: juristic, highLats: highLats)", widget)
        self.assertIn("WidgetCenter.shared.reloadAllTimelines()", manager)

    def test_font_call_sites_use_postscript_name(self):
        swift = "\n".join(path.read_text() for path in (ROOT / "Deen+").rglob("*.swift"))
        self.assertNotIn('"KFGQPC Uthmanic Script HAFS Regular"', swift)
        self.assertIn('"KFGQPCUthmanicScriptHAFS"', swift)


if __name__ == "__main__":
    unittest.main()
