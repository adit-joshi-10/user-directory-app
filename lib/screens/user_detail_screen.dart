import 'package:flutter/material.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';

class UserDetailScreen extends StatelessWidget {
  final User user;

  const UserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final letter = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    final tabColor = tabColorForLetter(letter);
    final catalogNumber = 'NO. ${user.id.toString().padLeft(4, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('Record')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border.all(color: AppColors.divider),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withOpacity(0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Alphabet tab, top-right, larger on the full record.
                Positioned(
                  top: 0,
                  right: 24,
                  child: Container(
                    width: 40,
                    height: 22,
                    decoration: BoxDecoration(
                      color: tabColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(3),
                        bottomRight: Radius.circular(3),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '@${user.username}',
                                  style: AppTypography.monoMuted,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            catalogNumber,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.brassDark,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Divider(color: AppColors.divider),
                      const SizedBox(height: 20),
                      _RecordSection(
                        heading: 'CONTACT',
                        rows: [
                          _RecordRow(Icons.alternate_email, 'Email', user.email),
                          _RecordRow(Icons.call_outlined, 'Phone', user.phone),
                          _RecordRow(Icons.language_outlined, 'Website', user.website),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _RecordSection(
                        heading: 'COMPANY',
                        rows: [
                          _RecordRow(Icons.business_outlined, 'Name', user.company.name),
                          _RecordRow(
                            Icons.format_quote_outlined,
                            'Motto',
                            user.company.catchPhrase,
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _RecordSection(
                        heading: 'ADDRESS',
                        rows: [
                          _RecordRow(
                            Icons.location_on_outlined,
                            'On File',
                            user.address.fullAddress,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordSection extends StatelessWidget {
  final String heading;
  final List<_RecordRow> rows;

  const _RecordSection({required this.heading, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 12),
        ...rows,
      ],
    );
  }
}

class _RecordRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _RecordRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.brassDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.inkMuted,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isNotEmpty ? value : '—',
                  style: AppTypography.mono,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
