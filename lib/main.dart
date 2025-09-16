import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'home_page.dart';
import 'plan_list_page.dart';
import 'plan_details_page.dart';
import 'drug_details_page.dart';

void main() => runApp(const PBXExchangeApp());

class PBXExchangeApp extends StatelessWidget {
  const PBXExchangeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pharmacy Benefits Exchange',
      theme: buildAppTheme(),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/planList': (context) => const PlanListPage(),
        '/planDetails': (context) => const PlanDetailsPage(),
        '/drug': (context) => const DrugDetailsPage(),
      },
    );
  }
}