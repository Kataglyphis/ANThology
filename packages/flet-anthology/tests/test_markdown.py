import unittest

import flet as ft
from flet_anthology import AnthologyMarkdown


class AnthologyMarkdownTest(unittest.TestCase):
    def test_is_a_layout_control_named_as_the_dart_extension_switches_on(self):
        self.assertTrue(issubclass(AnthologyMarkdown, ft.LayoutControl))
        self.assertEqual(AnthologyMarkdown()._c, "AnthologyMarkdown")

    def test_value_defaults_to_empty_and_is_kept(self):
        self.assertEqual(AnthologyMarkdown().value, "")
        self.assertEqual(AnthologyMarkdown(value="# Title").value, "# Title")


if __name__ == "__main__":
    unittest.main()
