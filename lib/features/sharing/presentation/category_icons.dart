import 'package:flutter/material.dart';

import '../domain/entities/store.dart';

IconData iconOf(Category category) => switch (category) {
  Category.food => Icons.rice_bowl_outlined,
  Category.drinks => Icons.local_drink_outlined,
  Category.clothes => Icons.checkroom_outlined,
  Category.hygiene => Icons.soap_outlined,
  Category.diapers => Icons.child_care_outlined,
  Category.bedding => Icons.bed_outlined,
  Category.medicines => Icons.medication_outlined,
  Category.firstAid => Icons.healing_outlined,
  Category.other => Icons.inventory_2_outlined,
};
