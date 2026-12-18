donationMinThresholdNis = 207
donationCreditRate = 0.35
donationIncomeCapRate = 0.3
pensionDefaultFeePercent = 0.22
pensionDefaultFeeRate = 0.0022
pensionAssumedReturn = 1.04
dayMs = 86400000
israelWinterOffsetMs = 7200000
dec31DayIndex = 20818
jan01DayIndex = 20819
feb28DayIndex = 20877

calculateDonationCredit = (totalDonationsNis: number, annualIncomeNis: number = 0) => {
  donations = Math.max(0, totalDonationsNis)
  income = Math.max(0, annualIncomeNis)
  if (donations <= donationMinThresholdNis) {
    return {
      eligible: false,
      totalDonationsNis: donations,
      annualIncomeNis: income,
      creditNis: 0,
      eligibleCapNis: 0,
      carryoverDonationsNis: 0,
      carryoverCreditEstimateNis: 0,
      note: "זיכוי מקבלים רק כשסך התרומות בשנה עולה על 207 ש\"ח לעמותה מוכרת (סעיף 46)."
    }
  }
  hasIncomeCap = income > 0 && donations > income * donationIncomeCapRate
  if (hasIncomeCap) {
    cap = Math.round(income * donationIncomeCapRate)
    credit = Math.round(cap * donationCreditRate)
    carryover = Math.round(donations - cap)
    carryoverCredit = Math.round(carryover * donationCreditRate)
    return {
      eligible: true,
      totalDonationsNis: donations,
      annualIncomeNis: income,
      creditNis: credit,
      eligibleCapNis: cap,
      carryoverDonationsNis: carryover,
      carryoverCreditEstimateNis: carryoverCredit,
      note: `החזר מקבלים על תרומות של עד 30% מההכנסה השנתית (עד ${cap} ש\"ח). על היתרה (${carryover} ש\"ח) מקבלים זיכוי בשלוש השנים הבאות. ההחזר בא ממס ההכנסה ששולם באותה שנה.`
    }
  }
  credit = Math.round(donations * donationCreditRate)
  incomeNote = income > 0 ? "" : " יש תקרה שנתית של 30% מההכנסה החייבת."
  return {
    eligible: true,
    totalDonationsNis: donations,
    annualIncomeNis: income,
    creditNis: credit,
    eligibleCapNis: income > 0 ? Math.round(income * donationIncomeCapRate) : 0,
    carryoverDonationsNis: 0,
    carryoverCreditEstimateNis: 0,
    note: `35% מתוך ${donations} ש\"ח שתרמתם.${incomeNote} ההחזר בא ממס ההכנסה ששולם באותה שנה, ולא ניתן לקבל יותר מהמס ששולם.`
  }
}

calculatePensionFeeSavings = (currentFeePercent: number, savingsBalanceNis: number) => {
  feePct = Math.max(0, currentFeePercent)
  balance = Math.max(0, savingsBalanceNis)
  f = feePct / 100
  if (f <= pensionDefaultFeeRate) {
    return {
      alreadyAtOrBelowBenchmark: true,
      currentFeePercent: feePct,
      benchmarkFeePercent: pensionDefaultFeePercent,
      savingsBalanceNis: balance,
      annualSavingsNis: 0,
      twentyYearSavingsNis: 0,
      note: "אתם כבר משלמים כמו בקרנות ברירת המחדל (0.22% מהצבירה) או פחות. כל הכבוד."
    }
  }
  annual = Math.round(balance * (f - pensionDefaultFeeRate))
  twentyYear = Math.round(
    balance * (Math.pow(pensionAssumedReturn - pensionDefaultFeeRate, 20) - Math.pow(pensionAssumedReturn - f, 20))
  )
  return {
    alreadyAtOrBelowBenchmark: false,
    currentFeePercent: feePct,
    benchmarkFeePercent: pensionDefaultFeePercent,
    savingsBalanceNis: balance,
    annualSavingsNis: annual,
    twentyYearSavingsNis: twentyYear,
    note: `אם תורידו מ-${feePct}% ל-0.22% (קרנות ברירת המחדל), תחסכו כ-${annual} ש\"ח בשנה וכ-${twentyYear} ש\"ח בעוד 20 שנה (בהנחת תשואה שנתית של 4% ובלי הפקדות נוספות; עם הפקדות חודשיות ההפרש גדול עוד יותר).`
  }
}

daysUntilCheckupDeadlinesFromMs = (nowMs: number) => {
  todayIlDayIndex = Math.floor((nowMs + israelWinterOffsetMs) / dayMs)
  daysToDec31 = dec31DayIndex - todayIlDayIndex
  daysToJan01 = jan01DayIndex - todayIlDayIndex
  daysToFeb28 = feb28DayIndex - todayIlDayIndex
  tax2020Status = daysToDec31 > 1
    ? `נשארו עוד ${daysToDec31} ימים להגיש בקשה להחזר מס על 2020 (עד 31.12.2026).`
    : daysToDec31 == 1
    ? "נשאר יום אחד (מחר 31.12.2026) להגיש בקשה להחזר מס על 2020."
    : daysToDec31 == 0
    ? "היום (31.12.2026) הוא היום האחרון להגיש בקשה להחזר מס על 2020."
    : "החלון על 2020 נסגר. אפשר עדיין לבקש החזר מס על 2021 עד 2026."
  return {
    daysToDec31_2026: daysToDec31,
    daysToJan01_2027: daysToJan01,
    daysToFeb28_2027: daysToFeb28,
    tax2020WindowOpen: daysToDec31 >= 0,
    tax2020Status: tax2020Status
  }
}

daysUntilCheckupDeadlines = () => {
  now = timestamp()
  return daysUntilCheckupDeadlinesFromMs(now.timestamp)
}
