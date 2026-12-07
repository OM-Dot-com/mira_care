import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/section_card.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  Future<void> _launchCall() async {
    final uri = Uri.parse('tel:${AppConstants.supportPhone}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _launchWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/${AppConstants.whatsappNumber}?text=Hello%20Mitra%20Care%20Support',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchEmail() async {
    final uri = Uri.parse(
      'mailto:${AppConstants.supportEmail}?subject=Support%20Inquiry%20-%20Mitra%20Care',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bannerText: 'Help & Support • Mitra Care Assistance',
      headerAction: IconButton(
        icon: const Icon(Icons.close, color: AppColors.darkText),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'We are here for you.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get in touch with our family support desk for any assistance with bookings, companion verification, or visit updates.',
            style: TextStyle(color: AppColors.cream, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 28),

          // Contact Cards
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Direct Support Channels',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.phone, color: AppColors.primary),
                  ),
                  title: const Text(
                    'Call Support',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(AppConstants.supportPhone),
                  trailing: ElevatedButton(
                    onPressed: _launchCall,
                    child: const Text('Call'),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.chat, color: Color(0xFF25D366)),
                  ),
                  title: const Text(
                    'WhatsApp Assistance',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('Chat with our support team instantly'),
                  trailing: ElevatedButton(
                    onPressed: _launchWhatsApp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Chat'),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.email, color: AppColors.darkText),
                  ),
                  title: const Text(
                    'Email Support',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(AppConstants.supportEmail),
                  trailing: ElevatedButton(
                    onPressed: _launchEmail,
                    child: const Text('Email'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // FAQ Section
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          SectionCard(
            child: Column(
              children: const [
                ExpansionTile(
                  title: Text(
                    'How are companions verified?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Every companion undergoes rigorous background checks, police verification, and reference validation by our operations team.',
                      ),
                    ),
                  ],
                ),
                Divider(),
                ExpansionTile(
                  title: Text(
                    'What is included in non-clinical companionship?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Companions provide conversation, hospital visit accompaniment, daily errands, and technology assistance. We do not provide nursing or medical procedures.',
                      ),
                    ),
                  ],
                ),
                Divider(),
                ExpansionTile(
                  title: Text(
                    'How do I make payments?',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'You can pay securely via UPI, Credit/Debit Card, or Net Banking through our secure checkout screen after booking confirmation.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          CustomButton(
            text: 'View Safety Guidelines',
            backgroundColor: AppColors.cream,
            textColor: AppColors.darkText,
            onPressed: () => context.push('/safety'),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
