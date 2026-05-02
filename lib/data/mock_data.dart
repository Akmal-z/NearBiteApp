import '../models/food.dart';
import '../models/restaurant.dart';

final List<Restaurant> restaurants = [
  Restaurant(
    id: "r1",
    name: "Healthy Village Kitchen",
    category: "Local",
    menu: [
      Food(
        id: "m1",
        name: "Nasi Kerabu",
        price: 8.5,
        calories: 450,
      ),
      Food(
        id: "m2",
        name: "Ayam Masak Halia",
        price: 7.00,
        calories: 120,
      ),
      Food(
        id: "m3",
        name: "Otak-Otak Kukus",
        price: 10.00,
        calories: 150,
      ),
    ],
  ),
  Restaurant(
    id: "r2",
    name: "Greens & Grills",
    category: "Fusion",
    menu: [
      Food(
        id: "m4",
        name: "Kerabu Mangga",
        price: 8.00,
        calories: 100,
      ),
      Food(
        id: "m5",
        name: "Ikan Siakap Stim Limau",
        price: 20.00,
        calories: 330,
      ),
    ],
  ),
];