# PocketPantry

**Name:** Joseph Naous  
**Student ID:** 202400721  
**Course:** GIN528 – Mobile Programming, Final Exam Part 1

## My three rules

| Rule | How I got it | Result |
|------|--------------|--------|
| A. Soon threshold | last digit of the ID is 1 → table says 1 or 6 = 3 days | **3 days** |
| B. Sort order | second-to-last digit is 2 (even) | **By expiry date** (fewest days left first, ties A–Z by name) |
| C. Extra field | digits 2+0+2+4+0+0+7+2+1 = 18; 18 ÷ 3 = 6 remainder 0 | **Price** (number ≥ 0, shown like `3.50 USD`) |

Status: daysLeft < 0 → Expired, 0 to 3 → Soon, above 3 → OK.

## Framework

Flutter (Dart). <!-- easier to code for android/ios apps, hot reload, easier access of mobile components etc  -->

## How to run

```bash
flutter pub get
flutter run
```

## How to run the tests

```bash
flutter test
```

## Screenshots

<!-- add one per screen -->
- List screen: `list.png`
- Detail screen: `detail.png`


## One thing I would improve

<!-- notifications, better ui this is very minimalistic using just the list, appbar etc features taught in class  -->
