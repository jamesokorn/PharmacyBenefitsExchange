import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/site_header.dart';

/// PlanDetailsPage
///
/// Full-page Plan Details experience with four sections:
///  • Plan Overview
///  • Top 20 Drugs
///  • Specialty
///  • Plan Customizations
class PlanDetailsPage extends StatelessWidget {
  const PlanDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: SiteHeader(
          showBack: true,
          logoAsset: 'assets/pbx_logo_header.png',
        ),
      ),
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Plan Overview'),
                    _planOverviewSection(),
                    const SizedBox(height: 24),
                    _sectionTitle('Top 20 Drugs'),
                    _top20DrugsSection(),
                    const SizedBox(height: 24),
                    _sectionTitle('Specialty'),
                    _specialtySection(),
                    const SizedBox(height: 24),
                    _sectionTitle('Plan Customizations'),
                    _planCustomizationsSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: darkNavy,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _planOverviewSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: const Text('Plan Overview content goes here.'),
    );
  }

  Widget _top20DrugsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: const Text('Top 20 Drugs content goes here.'),
    );
  }

  Widget _specialtySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: const Text('Specialty content goes here.'),
    );
  }

  Widget _planCustomizationsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: const Text('Plan Customizations content goes here.'),
    );
  }
}