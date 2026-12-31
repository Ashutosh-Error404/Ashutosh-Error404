import unittest
from verify import evaluate


class CheckTerm(unittest.TestCase):
    def test_valid(self):
        self.assertEqual(evaluate("T02", "by intro n k; omega")["status"], "pass")

    def test_different_statement(self):
        self.assertEqual(evaluate("T02", "by exact True.intro")["status"], "fail")

    def test_placeholder(self):
        for term in ["by sorry", "by admit", "by exact sorryAx _ true"]:
            with self.subTest(term=term):
                result = evaluate("T02", term)
                self.assertEqual(result["status"], "fail")
                self.assertIn("sorryAx", result["diagnostic"])

    def test_trailing_command(self):
        result = evaluate("T02", "by intro n k; omega\n#check Nat")
        self.assertEqual(result["status"], "fail")
        self.assertIn("Expected exactly one proof term", result["diagnostic"])

    def test_unknown_target(self):
        with self.assertRaises(ValueError):
            evaluate("True", "by trivial")

    def test_size(self):
        self.assertEqual(evaluate("T02", "α" * 20000)["status"], "oversized")

    def test_timeout(self):
        self.assertEqual(evaluate("T01", "by intro x y c h; omega", timeout=0)["status"],
                         "timeout")
