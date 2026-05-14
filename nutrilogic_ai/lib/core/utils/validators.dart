String? validateHeightCm(String value) {
  final height = double.tryParse(value);
  if (height == null) {
    return 'Enter height in cm';
  }
  if (height < 50 || height > 300) {
    return 'Height must be 50-300 cm';
  }
  return null;
}

String? validateWeightKg(String value) {
  final weight = double.tryParse(value);
  if (weight == null) {
    return 'Enter weight in kg';
  }
  if (weight < 10 || weight > 500) {
    return 'Weight must be 10-500 kg';
  }
  return null;
}

String? validateHeightFeet(String value) {
  final feet = int.tryParse(value);
  if (feet == null) {
    return 'Enter feet';
  }
  if (feet < 1 || feet > 9) {
    return 'Feet must be 1-9';
  }
  return null;
}

String? validateHeightInches(String value) {
  final inches = int.tryParse(value);
  if (inches == null) {
    return 'Enter inches';
  }
  if (inches < 0 || inches > 11) {
    return 'Inches must be 0-11';
  }
  return null;
}

String? validateWeightLbs(String value) {
  final weight = double.tryParse(value);
  if (weight == null) {
    return 'Enter weight in lbs';
  }
  if (weight < 22 || weight > 1100) {
    return 'Weight must be 22-1100 lbs';
  }
  return null;
}

String? validateAge(String value) {
  final age = int.tryParse(value);
  if (age == null) {
    return 'Enter age';
  }
  if (age < 10 || age > 120) {
    return 'Age must be 10-120';
  }
  return null;
}
