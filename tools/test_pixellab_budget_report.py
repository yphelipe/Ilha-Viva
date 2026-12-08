import unittest
from pixellab_budget_report import budget_report

class BudgetReportTests(unittest.TestCase):
    def test_charges_all_states_and_distinguishes_balance(self):
        ledger = {"balance_verified": 1995, "balance_verified_at": "old", "lot5_authorized": True, "lot5_gate": 2, "entries": [
            {"id": "a", "phase": "lot5", "category": "actions", "status": "settled", "actual": 5, "balance_before": 2000, "balance_after": 1995},
            {"id": "b", "phase": "lot5", "category": "actions", "status": "failed", "actual": 1, "balance_before": 1995, "balance_after": 1994},
            {"id": "c", "phase": "lot5", "category": "actions", "status": "failed", "actual": 0, "balance_before": 1994, "balance_after": 1994},
        ]}
        report = budget_report(ledger)
        for expected in ("**6**", "liquidados: 5", "zero conhecido: 1", "Falhas cobradas: 1 (1 créditos)", "**1994**", "| lot5 | 6 |", "Falha cobrada: b", "autorizado no ledger = True; gate = 2"):
            self.assertIn(expected, report)

    def test_flags_unknown_duplicate_and_divergence(self):
        ledger = {"entries": [
            {"id": "a", "phase": "pilot", "category": "characters", "status": "settled", "actual": 4, "balance_before": 100, "balance_after": 100},
            {"id": "a", "phase": "pilot", "category": "characters", "status": "failed", "actual": None},
        ]}
        report = budget_report(ledger)
        self.assertIn("IDs duplicados: a", report)
        self.assertIn("Custo ausente/inválido: a", report)
        self.assertIn("Diferença de saldo: a", report)
        self.assertIn("zero conhecido: 0", report)
        self.assertIn("**4**", report)

    def test_empty_report_never_authorizes_generation(self):
        report = budget_report({"entries": []})
        self.assertIn("**0**", report)
        self.assertIn("Saldo não equivale a autorização", report)
        self.assertIn("não registrado", report)

if __name__ == "__main__":
    unittest.main()
