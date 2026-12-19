// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

// App Theme Palette
const Color gold = Color(0xFFD6AD60);
const Color lightGold = Color(0xFFFFD98A);
const Color darkGold = Color(0xFF8D682C);
const Color background = Color(0xFF090B10);
const Color surface = Color(0xFF151922);
const Color muted = Color(0xFF9297A3);
const Color alertRed = Color(0xFFE53935);

class ExplorerPlace {
  final String name;
  final String district;
  final String category;
  final String description;
  final String type;
  final IconData icon;

  const ExplorerPlace({
    required this.name,
    required this.district,
    required this.category,
    required this.description,
    required this.type,
    required this.icon,
  });
}

const List<String> districts = [
  'Adilabad',
  'Bhadradri Kothagudem',
  'Hanumakonda',
  'Hyderabad',
  'Jagtial',
  'Jangaon',
  'Jayashankar Bhupalpally',
  'Jogulamba Gadwal',
  'Kamareddy',
  'Karimnagar',
  'Khammam',
  'Kumuram Bheem',
  'Mahabubabad',
  'Mahabubnagar',
  'Mancherial',
  'Medak',
  'Medchal-Malkajgiri',
  'Mulugu',
  'Nagarkurnool',
  'Nalgonda',
  'Narayanpet',
  'Nirmal',
  'Nizamabad',
  'Peddapalli',
  'Rajanna Sircilla',
  'Rangareddy',
  'Sangareddy',
  'Siddipet',
  'Suryapet',
  'Vikarabad',
  'Wanaparthy',
  'Warangal',
  'Yadadri Bhuvanagiri',
];

const List<ExplorerPlace> places = [
  ExplorerPlace(
    name: 'Osmania University',
    district: 'Hyderabad',
    category: 'College',
    type: 'University',
    icon: Icons.school,
    description:
        'One of the historic universities in India, established in 1918. It is known for its academic heritage and iconic campus architecture.',
  ),
  ExplorerPlace(
    name: 'University of Hyderabad',
    district: 'Hyderabad',
    category: 'College',
    type: 'University',
    icon: Icons.school,
    description:
        'A major central university known for higher education, research and its scenic campus.',
  ),
  ExplorerPlace(
    name: 'Charminar',
    district: 'Hyderabad',
    category: 'Historical',
    type: 'Monument',
    icon: Icons.account_balance,
    description:
        'An iconic monument of Hyderabad and one of the most recognised landmarks of Telangana.',
  ),
  ExplorerPlace(
    name: 'Golconda Fort',
    district: 'Hyderabad',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A historic fort known for its impressive architecture, gateways and heritage.',
  ),
  ExplorerPlace(
    name: 'Salar Jung Museum',
    district: 'Hyderabad',
    category: 'Historical',
    type: 'Museum',
    icon: Icons.museum,
    description:
        'A famous museum housing art, sculptures, manuscripts and historical collections.',
  ),
  ExplorerPlace(
    name: 'Kakatiya University',
    district: 'Hanumakonda',
    category: 'College',
    type: 'University',
    icon: Icons.school,
    description:
        'A public university located in Hanumakonda, serving students through multiple academic disciplines.',
  ),
  ExplorerPlace(
    name: 'Thousand Pillar Temple',
    district: 'Hanumakonda',
    category: 'Historical',
    type: 'Temple',
    icon: Icons.temple_hindu,
    description:
        'A remarkable Kakatiya-era temple known for its intricate stone carvings and architecture.',
  ),
  ExplorerPlace(
    name: 'Warangal Fort',
    district: 'Warangal',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A major heritage site associated with the Kakatiya dynasty and its architectural legacy.',
  ),
  ExplorerPlace(
    name: 'Ramappa Temple',
    district: 'Mulugu',
    category: 'Historical',
    type: 'UNESCO Heritage',
    icon: Icons.temple_hindu,
    description:
        'A UNESCO World Heritage Site celebrated for its Kakatiya-era temple architecture.',
  ),
  ExplorerPlace(
    name: 'Medak Cathedral',
    district: 'Medak',
    category: 'Historical',
    type: 'Church',
    icon: Icons.account_balance,
    description:
        'A landmark church known for its impressive architecture and stained-glass windows.',
  ),
  ExplorerPlace(
    name: 'Bhadrachalam Temple',
    district: 'Bhadradri Kothagudem',
    category: 'Tourism',
    type: 'Temple',
    icon: Icons.temple_hindu,
    description:
        'A famous Sri Rama temple located on the banks of the Godavari River.',
  ),
  ExplorerPlace(
    name: 'Yadadri Temple',
    district: 'Yadadri Bhuvanagiri',
    category: 'Tourism',
    type: 'Temple',
    icon: Icons.temple_hindu,
    description:
        'A well-known Lakshmi Narasimha Swamy temple and an important pilgrimage destination.',
  ),
  ExplorerPlace(
    name: 'Bhongir Fort',
    district: 'Yadadri Bhuvanagiri',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A hilltop fort with a distinctive rocky landscape and historical significance.',
  ),
  ExplorerPlace(
    name: 'Alampur Temples',
    district: 'Jogulamba Gadwal',
    category: 'Historical',
    type: 'Temple Complex',
    icon: Icons.temple_hindu,
    description:
        'A group of historic temples associated with the Chalukya architectural tradition.',
  ),
  ExplorerPlace(
    name: 'Nagarjuna Sagar',
    district: 'Nalgonda',
    category: 'Tourism',
    type: 'Dam',
    icon: Icons.water,
    description:
        'A major dam and scenic destination on the Krishna River.',
  ),
  ExplorerPlace(
    name: 'Elgandal Fort',
    district: 'Karimnagar',
    category: 'Historical',
    type: 'Fort',
    icon: Icons.castle,
    description:
        'A historic fort near Karimnagar associated with different ruling dynasties.',
  ),
];
