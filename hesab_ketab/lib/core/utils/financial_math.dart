import 'dart:math';

/// Mathematical models and numerical solvers for HesabKetab
class FinancialMath {
  /// Solves for the exact Implied Annual Percentage Rate (APR) of a loan
  /// using the Bisection Numerical Method (80 iterations).
  ///
  /// P: Principal loan amount
  /// monthlyPayment: Stated monthly payment (A)
  /// months: Total number of installments (n)
  /// Returns: Annual Percentage Rate in percentage (e.g. 18.5 for 18.5%)
  static double calculateImpliedApr({
    required double principal,
    required double monthlyPayment,
    required int months,
  }) {
    if (principal <= 0 || monthlyPayment <= 0 || months <= 0) return 0.0;
    
    double totalPaid = monthlyPayment * months;
    if (totalPaid <= principal) {
      return 0.0; // 0% interest or gift
    }

    // Function f(r) = P * r / (1 - (1 + r)^(-n)) - A = 0
    // Simplified: f(r) = P * r - A * (1 - pow(1 + r, -n))
    double f(double r) {
      return principal * r - monthlyPayment * (1.0 - pow(1.0 + r, -months));
    }

    double low = 0.0000001;
    double high = 5.0; // Up to 500% monthly rate (covers any extreme rate)

    // Bisection search with 80 iterations
    for (int i = 0; i < 80; i++) {
      double mid = (low + high) / 2.0;
      double val = f(mid);
      if (val > 0) {
        high = mid;
      } else {
        low = mid;
      }
    }

    double monthlyRate = (low + high) / 2.0;
    double annualRate = monthlyRate * 12.0 * 100.0;
    return (annualRate * 100).roundToDouble() / 100.0; // 2 decimal places
  }

  /// Calculates monthly payment given principal, APR %, and months
  static double calculateMonthlyPayment({
    required double principal,
    required double aprPercent,
    required int months,
  }) {
    if (principal <= 0 || months <= 0) return 0.0;
    if (aprPercent <= 0) return principal / months;

    double monthlyRate = (aprPercent / 100.0) / 12.0;
    double payment = (principal * monthlyRate) / (1.0 - pow(1.0 + monthlyRate, -months));
    return payment;
  }

  /// Generates a full month-by-month loan amortization schedule
  static List<AmortizationRow> generateAmortizationSchedule({
    required double principal,
    required double monthlyPayment,
    required double aprPercent,
    required int months,
  }) {
    List<AmortizationRow> schedule = [];
    double remaining = principal;
    double monthlyRate = (aprPercent / 100.0) / 12.0;

    for (int month = 1; month <= months; month++) {
      double interest = remaining * monthlyRate;
      double principalPart = monthlyPayment - interest;
      if (principalPart > remaining || month == months) {
        principalPart = remaining;
      }
      remaining = max(0.0, remaining - principalPart);

      schedule.add(AmortizationRow(
        monthIndex: month,
        payment: principalPart + interest,
        principalPaid: principalPart,
        interestPaid: interest,
        remainingBalance: remaining,
      ));

      if (remaining <= 0.001) break;
    }
    return schedule;
  }

  /// Simulates Debt Payoff using Snowball or Avalanche strategies.
  /// Rollover mechanism: As debts are paid off, their minimum payments
  /// roll over into the extra payoff budget.
  static DebtSimulationResult simulateDebtPayoff({
    required List<DebtItem> debts,
    required double extraMonthlyBudget,
    required DebtStrategy strategy,
  }) {
    if (debts.isEmpty) {
      return DebtSimulationResult(
        strategy: strategy,
        totalMonths: 0,
        totalInterestPaid: 0,
        totalPrincipal: 0,
        monthlyHistory: [],
      );
    }

    // Clone debts to track mutable balances
    List<_SimDebt> simDebts = debts
        .map((d) => _SimDebt(
              id: d.id,
              name: d.name,
              balance: d.balance,
              minPayment: d.minPayment,
              apr: d.apr,
            ))
        .toList();

    double totalPrincipal = debts.fold(0.0, (acc, d) => acc + d.balance);
    double cumulativeInterest = 0.0;
    int currentMonth = 0;
    List<DebtMonthlySnapshot> history = [];

    const int maxMonths = 360; // 30-year safety limit

    while (currentMonth < maxMonths) {
      bool anyActive = simDebts.any((d) => d.balance > 0.01);
      if (!anyActive) break;

      currentMonth++;

      // 1. Accrue monthly interest on all active debts
      for (var d in simDebts) {
        if (d.balance > 0.01) {
          double monthlyInterest = d.balance * ((d.apr / 100.0) / 12.0);
          d.balance += monthlyInterest;
          cumulativeInterest += monthlyInterest;
        }
      }

      // 2. Pay minimum payments
      double freedMinimums = 0.0;
      for (var d in simDebts) {
        if (d.balance > 0.01) {
          double pay = min(d.balance, d.minPayment);
          d.balance -= pay;
          if (d.balance <= 0.01) {
            d.balance = 0.0;
            freedMinimums += (d.minPayment - pay);
          }
        } else {
          freedMinimums += d.minPayment;
        }
      }

      // 3. Pool extra budget + freed rollover minimums
      double availableSnowball = extraMonthlyBudget + freedMinimums;

      // 4. Sort active debts according to selected strategy
      List<_SimDebt> activeDebts = simDebts.where((d) => d.balance > 0.01).toList();
      if (strategy == DebtStrategy.snowball) {
        // Snowball: lowest balance first
        activeDebts.sort((a, b) => a.balance.compareTo(b.balance));
      } else {
        // Avalanche: highest APR first
        activeDebts.sort((a, b) => b.apr.compareTo(a.apr));
      }

      // 5. Apply snowball pool to top priority debt(s)
      for (var target in activeDebts) {
        if (availableSnowball <= 0) break;
        double pay = min(target.balance, availableSnowball);
        target.balance -= pay;
        availableSnowball -= pay;
      }

      double totalRemaining = simDebts.fold(0.0, (acc, d) => acc + d.balance);
      history.add(DebtMonthlySnapshot(
        month: currentMonth,
        totalRemaining: totalRemaining,
        cumulativeInterest: cumulativeInterest,
        settledCount: simDebts.where((d) => d.balance <= 0.01).length,
      ));
    }

    return DebtSimulationResult(
      strategy: strategy,
      totalMonths: currentMonth,
      totalInterestPaid: cumulativeInterest,
      totalPrincipal: totalPrincipal,
      monthlyHistory: history,
    );
  }

  /// Month-end spending forecast based on daily variable burn rate & fixed obligations
  static MonthEndForecast calculateMonthEndForecast({
    required double incomeSoFar,
    required double fixedExpensesTotal,
    required double variableExpensesSoFar,
    required int currentDayOfMonth,
    required int totalDaysInMonth,
  }) {
    int remainingDays = max(0, totalDaysInMonth - currentDayOfMonth);
    double dailyVariableRate = currentDayOfMonth > 0
        ? (variableExpensesSoFar / currentDayOfMonth)
        : 0.0;

    double projectedVariable = dailyVariableRate * remainingDays;
    double totalProjectedExpenses =
        variableExpensesSoFar + projectedVariable + fixedExpensesTotal;
    double projectedNetSavings = incomeSoFar - totalProjectedExpenses;

    ForecastStatus status;
    if (projectedNetSavings < 0) {
      status = ForecastStatus.deficit;
    } else if (totalProjectedExpenses > (incomeSoFar * 0.85)) {
      status = ForecastStatus.warning;
    } else {
      status = ForecastStatus.safe;
    }

    return MonthEndForecast(
      dailyVariableBurnRate: dailyVariableRate,
      remainingDays: remainingDays,
      projectedVariableExpenses: projectedVariable,
      totalProjectedExpenses: totalProjectedExpenses,
      projectedNetSavings: projectedNetSavings,
      status: status,
    );
  }
}

enum DebtStrategy {
  snowball,   // Lowest balance first (psychological momentum)
  avalanche,  // Highest APR first (mathematically optimal)
}

enum ForecastStatus {
  safe,
  warning,
  deficit,
}

class DebtItem {
  final String id;
  final String name;
  final double balance;
  final double minPayment;
  final double apr;

  const DebtItem({
    required this.id,
    required this.name,
    required this.balance,
    required this.minPayment,
    required this.apr,
  });
}

class _SimDebt {
  final String id;
  final String name;
  double balance;
  final double minPayment;
  final double apr;

  _SimDebt({
    required this.id,
    required this.name,
    required this.balance,
    required this.minPayment,
    required this.apr,
  });
}

class DebtMonthlySnapshot {
  final int month;
  final double totalRemaining;
  final double cumulativeInterest;
  final int settledCount;

  const DebtMonthlySnapshot({
    required this.month,
    required this.totalRemaining,
    required this.cumulativeInterest,
    required this.settledCount,
  });
}

class DebtSimulationResult {
  final DebtStrategy strategy;
  final int totalMonths;
  final double totalInterestPaid;
  final double totalPrincipal;
  final List<DebtMonthlySnapshot> monthlyHistory;

  const DebtSimulationResult({
    required this.strategy,
    required this.totalMonths,
    required this.totalInterestPaid,
    required this.totalPrincipal,
    required this.monthlyHistory,
  });

  double get totalPaid => totalPrincipal + totalInterestPaid;
}

class AmortizationRow {
  final int monthIndex;
  final double payment;
  final double principalPaid;
  final double interestPaid;
  final double remainingBalance;

  const AmortizationRow({
    required this.monthIndex,
    required this.payment,
    required this.principalPaid,
    required this.interestPaid,
    required this.remainingBalance,
  });
}

class MonthEndForecast {
  final double dailyVariableBurnRate;
  final int remainingDays;
  final double projectedVariableExpenses;
  final double totalProjectedExpenses;
  final double projectedNetSavings;
  final ForecastStatus status;

  double get projectedSavings => projectedNetSavings;

  const MonthEndForecast({
    required this.dailyVariableBurnRate,
    required this.remainingDays,
    required this.projectedVariableExpenses,
    required this.totalProjectedExpenses,
    required this.projectedNetSavings,
    required this.status,
  });
}
