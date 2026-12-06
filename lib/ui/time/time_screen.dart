import 'package:flutter/material.dart';
import 'package:islami_app/theme/colors.dart';
import 'package:islami_app/ui/time/azkar_details_screen.dart';
import 'package:islami_app/ui/time/fav_azkar_screen.dart';
import 'package:islami_app/ui/time/widgets/prayer_card.dart';
import 'package:islami_app/ui/duaa/duaa_screen.dart';

class TimeScreen extends StatefulWidget {
  const TimeScreen({super.key});

  @override
  State<TimeScreen> createState() => _TimeScreenState();
}

class _TimeScreenState extends State<TimeScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/Background_time_screen.png"),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        children: [
          Image.asset("assets/images/img_header.png"),
          const SizedBox(height: 20),
          // Prayer Time Card (GPS + API + DB cache)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: PrayerCard(),
          ),
          const SizedBox(height: 30),
          
          // قسم الأذكار مع زر المفضلة
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Azkar',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                // زر الذهاب للمفضلة
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, DuaaScreen.routeName);
                  },
                  icon: const Icon(Icons.menu_book, color: AppColors.black, size: 18),
                  label: const Text("Duaa", style: TextStyle(color: AppColors.black)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, FavAzkarScreen.routeName);
                  },
                  icon: const Icon(Icons.favorite, color: AppColors.black, size: 18),
                  label: const Text("Favorites", style: TextStyle(color: AppColors.black)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildAzkarCard(context, 'Evening Azkar', 'assets/images/evening_azkar.png'),
                  _buildAzkarCard(context, 'Morning Azkar', 'assets/images/morning_azkar.png'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAzkarCard(BuildContext context, String title, String imagePath) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, AzkarDetailsScreen.routeName, arguments: title),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold, width: 2),
          image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
        ),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Colors.black.withOpacity(0.5)),
          child: Center(
            child: Text(title, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.gold, fontSize: 18, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}
