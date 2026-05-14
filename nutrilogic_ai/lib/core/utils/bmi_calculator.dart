enum BmiCategory {
  underweight,
  normalWeight,
  overweight,
  obeseClassI,
  obeseClassII,
  obeseClassIII,
}

class BmiResult {
  const BmiResult({
    required this.bmi,
    required this.category,
    required this.bmr,
    required this.tdee,
    required this.timestamp,
  });

  final double bmi;
  final BmiCategory category;
  final double bmr;
  final double tdee;
  final DateTime timestamp;
}

double calculateBmi({required double weightKg, required double heightCm}) {
  final heightM = heightCm / 100.0;
  if (heightM <= 0) {
    return 0;
  }
  final bmi = weightKg / (heightM * heightM);
  return _roundTo1Decimal(bmi);
}

BmiCategory classifyBmi(double bmi) {
  if (bmi < 18.5) {
    return BmiCategory.underweight;
  }
  if (bmi < 25.0) {
    return BmiCategory.normalWeight;
  }
  if (bmi < 30.0) {
    return BmiCategory.overweight;
  }
  if (bmi < 35.0) {
    return BmiCategory.obeseClassI;
  }
  if (bmi < 40.0) {
    return BmiCategory.obeseClassII;
  }
  return BmiCategory.obeseClassIII;
}

double calculateBmr({
  required double weightKg,
  required double heightCm,
  required int age,
  required String gender,
}) {
  final isFemale = gender.toLowerCase() == 'female';
  final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
  final adjustment = isFemale ? -161 : 5;
  return _roundTo1Decimal(base + adjustment);
}

double calculateTdee({
  required double bmr,
  required double activityMultiplier,
}) {
  return _roundTo1Decimal(bmr * activityMultiplier);
}

BmiResult computeBmiResult({
  required double weightKg,
  required double heightCm,
  required int age,
  required String gender,
  required double activityMultiplier,
  DateTime? timestamp,
}) {
  final bmi = calculateBmi(weightKg: weightKg, heightCm: heightCm);
  final category = classifyBmi(bmi);
  final bmr = calculateBmr(
    weightKg: weightKg,
    heightCm: heightCm,
    age: age,
    gender: gender,
  );
  final tdee = calculateTdee(bmr: bmr, activityMultiplier: activityMultiplier);
  return BmiResult(
    bmi: bmi,
    category: category,
    bmr: bmr,
    tdee: tdee,
    timestamp: timestamp ?? DateTime.now(),
  );
}

String bmiCategoryLabel(BmiCategory category) {
  switch (category) {
    case BmiCategory.underweight:
      return 'Underweight';
    case BmiCategory.normalWeight:
      return 'Normal Weight';
    case BmiCategory.overweight:
      return 'Overweight';
    case BmiCategory.obeseClassI:
      return 'Obese Class I';
    case BmiCategory.obeseClassII:
      return 'Obese Class II';
    case BmiCategory.obeseClassIII:
      return 'Obese Class III';
  }
}

String bmiCategoryStorage(BmiCategory category) {
  return bmiCategoryLabel(category);
}

BmiCategory bmiCategoryFromStorage(String value) {
  switch (value.toLowerCase()) {
    case 'underweight':
      return BmiCategory.underweight;
    case 'normal weight':
      return BmiCategory.normalWeight;
    case 'overweight':
      return BmiCategory.overweight;
    case 'obese class i':
      return BmiCategory.obeseClassI;
    case 'obese class ii':
      return BmiCategory.obeseClassII;
    case 'obese class iii':
      return BmiCategory.obeseClassIII;
    default:
      return BmiCategory.normalWeight;
  }
}

double _roundTo1Decimal(double value) {
  return double.parse(value.toStringAsFixed(1));
}
