import { calculateDonationCredit, calculatePensionFeeSavings, daysUntilCheckupDeadlinesFromMs } from "../scripts/checkup-2027.ss"

testDonationBelowThreshold = () => {
  res = calculateDonationCredit({ totalDonationsNis: 207, annualIncomeNis: 120000 })
  assert({ condition: res.eligible == false, message: "207 NIS should not be eligible" })
  assert({ condition: res.creditNis == 0, message: "credit at threshold 207 should be 0" })
  return true
}

testDonationNormalCredit = () => {
  res = calculateDonationCredit({ totalDonationsNis: 1000, annualIncomeNis: 120000 })
  assert({ condition: res.eligible == true, message: "1000 NIS should be eligible" })
  assert({ condition: res.creditNis == 350, message: "35% of 1000 should be 350" })
  assert({ condition: res.carryoverDonationsNis == 0, message: "no carryover under 30% cap" })
  return true
}

testDonationOverIncomeCap = () => {
  res = calculateDonationCredit({ totalDonationsNis: 50000, annualIncomeNis: 100000 })
  assert({ condition: res.eligibleCapNis == 30000, message: "cap should be 30% of 100000 = 30000" })
  assert({ condition: res.creditNis == 10500, message: "35% of 30000 should be 10500" })
  assert({ condition: res.carryoverDonationsNis == 20000, message: "carryover should be 20000" })
  return true
}

testPensionAtOrBelowBenchmark = () => {
  res = calculatePensionFeeSavings({ currentFeePercent: 0.22, savingsBalanceNis: 300000 })
  assert({ condition: res.alreadyAtOrBelowBenchmark == true, message: "0.22% should be at benchmark" })
  assert({ condition: res.annualSavingsNis == 0, message: "annual savings should be 0" })
  return true
}

testPensionAboveBenchmark = () => {
  res = calculatePensionFeeSavings({ currentFeePercent: 0.5, savingsBalanceNis: 300000 })
  assert({ condition: res.alreadyAtOrBelowBenchmark == false, message: "0.5% should be above benchmark" })
  assert({ condition: res.annualSavingsNis == 840, message: "300000 * (0.005 - 0.0022) = 840" })
  assert({ condition: res.twentyYearSavingsNis > 30000, message: "20-year compounded savings should exceed 30000" })
  return true
}

testDeadlinesCountdown = () => {
  dec18NoonUtcMs = 1797595200000
  res = daysUntilCheckupDeadlinesFromMs({ nowMs: dec18NoonUtcMs })
  assert({ condition: res.daysToDec31_2026 == 13, message: "Dec 18 to Dec 31 should be 13 days" })
  assert({ condition: res.daysToJan01_2027 == 14, message: "Dec 18 to Jan 1 should be 14 days" })
  assert({ condition: res.daysToFeb28_2027 == 72, message: "Dec 18 to Feb 28 should be 72 days" })
  assert({ condition: res.tax2020WindowOpen == true, message: "window should be open on Dec 18" })
  return true
}
