import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/public_api_service.dart';
import '../theme/app_colors.dart';

/// Page À propos : présentation de Makena, contact email et téléphone.
class ClientAProposScreen extends StatefulWidget {
  const ClientAProposScreen({super.key});

  @override
  State<ClientAProposScreen> createState() => _ClientAProposScreenState();
}

class _ClientAProposScreenState extends State<ClientAProposScreen> {
  bool _loading = true;
  String _siteName = 'Makena';
  String? _contactEmail = 'contact@makena.pro';
  String? _contactPhone = '+229 01 67 53 98 02';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _loading = true);
    final settings = await PublicApiService.getSiteSettings();
    if (mounted) {
      setState(() {
        _loading = false;
        _siteName = settings['site_name'] as String? ?? 'Makena';
        _contactEmail = settings['contact_email'] as String? ?? 'contact@makena.pro';
        _contactPhone = settings['contact_phone'] as String?;
      });
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Text(
            'À propos',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.makenaBlue,
                ),
          ),
          const SizedBox(height: 24),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: AppColors.makenaOrange),
              ),
            )
          else ...[
            _SectionCard(
              icon: Icons.business_center,
              title: 'Qui sommes-nous ?',
              child: Text(
                '$_siteName est une plateforme de mise en relation entre les clients et les professionnels de l\'automobile. Trouvez un garage, un mécanicien, un électricien auto, un peintre ou un vulcanisateur près de chez vous.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.grey.shade800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SectionCard(
              icon: Icons.directions_car,
              title: 'Ce que nous faisons',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bullet(text: 'Recherche de professionnels par ville et par type de métier'),
                  _Bullet(text: 'Réseau de garagistes qualifiés et vérifiés'),
                  _Bullet(text: 'Contact direct : téléphone, WhatsApp, email'),
                  _Bullet(text: 'Professionnels Premium mis en avant'),
                  _Bullet(text: 'Localisation et itinéraire vers le garage'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Nous contacter',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 12),
            if (_contactPhone != null && _contactPhone!.trim().isNotEmpty)
              _ContactTile(
                icon: Icons.phone,
                label: 'Téléphone',
                value: _contactPhone!,
                onTap: () => _launchUrl('tel:${_contactPhone!.replaceAll(' ', '')}'),
              ),
            if (_contactEmail != null && _contactEmail!.trim().isNotEmpty)
              _ContactTile(
                icon: Icons.email,
                label: 'Email',
                value: _contactEmail!,
                onTap: () => _launchUrl('mailto:$_contactEmail'),
              ),
            const SizedBox(height: 32),
            Text(
              '© ${DateTime.now().year} $_siteName. Tous droits réservés.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.makenaBlue, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.makenaBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.makenaOrange,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: AppColors.makenaBlue),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.makenaBlue,
          ),
        ),
        trailing: const Icon(Icons.open_in_new, size: 18, color: AppColors.makenaOrange),
        onTap: onTap,
      ),
    );
  }
}
