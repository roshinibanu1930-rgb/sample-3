import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/preferences_store.dart';
import '../theme/app_theme.dart';
import '../widgets/event_card.dart';

class _GiftIdea {
  const _GiftIdea({
    required this.title,
    required this.subtitle,
    required this.occasion,
    required this.relationship,
    required this.category,
    required this.icon,
    required this.pastelColor,
    required this.iconColor,
  });

  final String title;
  final String subtitle;
  final String occasion;
  final String relationship;
  final String category;
  final IconData icon;
  final Color pastelColor;
  final Color iconColor;
}

class _MessageTemplate {
  const _MessageTemplate({
    required this.title,
    required this.occasion,
    required this.message,
    required this.pastelColor,
    required this.iconColor,
  });

  final String title;
  final String occasion;
  final String message;
  final Color pastelColor;
  final Color iconColor;
}

class IdeasScreen extends StatefulWidget {
  const IdeasScreen({super.key, required this.prefs});

  final PreferencesStore prefs;

  @override
  State<IdeasScreen> createState() => _IdeasScreenState();
}

class _IdeasScreenState extends State<IdeasScreen> {
  String _selectedOccasion = 'All';
  String _selectedRelationship = 'All';

  static const _occasions = ['All', 'Birthday', 'Anniversary', 'Special Day'];
  static const _relationships = ['All', 'Family', 'Friend', 'Partner', 'Colleague'];

  static const _ideas = <_GiftIdea>[
    _GiftIdea(
      title: 'Scented Candle Set',
      subtitle: 'Cozy & relaxing home gift',
      occasion: 'Birthday',
      relationship: 'Friend',
      category: 'Cozy & Practical',
      icon: Icons.card_giftcard_outlined,
      pastelColor: AppTheme.softPink,
      iconColor: Color(0xFFD6457A),
    ),
    _GiftIdea(
      title: 'Photo Memory Album',
      subtitle: 'Personalized keepsake of shared moments',
      occasion: 'Anniversary',
      relationship: 'Partner',
      category: 'Personalized Keepsakes',
      icon: Icons.photo_album_outlined,
      pastelColor: AppTheme.softLavender,
      iconColor: AppTheme.primaryPurple,
    ),
    _GiftIdea(
      title: 'Family Dinner Voucher',
      subtitle: 'Warm evening together at a favorite spot',
      occasion: 'Anniversary',
      relationship: 'Family',
      category: 'Experiences',
      icon: Icons.restaurant_outlined,
      pastelColor: AppTheme.softMint,
      iconColor: Color(0xFF1E8E68),
    ),
    _GiftIdea(
      title: 'Custom Desk Plant',
      subtitle: 'Brightens any workspace',
      occasion: 'Special Day',
      relationship: 'Colleague',
      category: 'Cozy & Practical',
      icon: Icons.local_florist_outlined,
      pastelColor: AppTheme.softMint,
      iconColor: Color(0xFF1E8E68),
    ),
    _GiftIdea(
      title: 'Handwritten Greeting Box',
      subtitle: 'Letters & small treats tailored to them',
      occasion: 'Birthday',
      relationship: 'Family',
      category: 'Personalized Keepsakes',
      icon: Icons.mail_outline,
      pastelColor: AppTheme.softButter,
      iconColor: Color(0xFFB7791F),
    ),
    _GiftIdea(
      title: 'Weekend Coffee Tasting',
      subtitle: 'Fun outing to celebrate together',
      occasion: 'Birthday',
      relationship: 'Partner',
      category: 'Experiences',
      icon: Icons.local_cafe_outlined,
      pastelColor: AppTheme.softSky,
      iconColor: Color(0xFF2B6CB0),
    ),
  ];

  static const _templates = <_MessageTemplate>[
    _MessageTemplate(
      title: 'Warm Birthday Wish',
      occasion: 'Birthday',
      message:
          'Wishing you a wonderful birthday filled with laughter, love, and all your favorite moments. May the year ahead bring you joy and good health!',
      pastelColor: AppTheme.softPink,
      iconColor: Color(0xFFD6457A),
    ),
    _MessageTemplate(
      title: 'Heartfelt Anniversary Note',
      occasion: 'Anniversary',
      message:
          'Happy Anniversary! Celebrating another wonderful year of love, kindness, and beautiful memories together. Wishing you many more joyful years ahead.',
      pastelColor: AppTheme.softLavender,
      iconColor: AppTheme.primaryPurple,
    ),
    _MessageTemplate(
      title: 'Special Occasion Cheer',
      occasion: 'Special Day',
      message:
          'Congratulations on this special milestone! So proud of you and wishing you continued happiness, success, and bright days ahead.',
      pastelColor: AppTheme.softMint,
      iconColor: Color(0xFF1E8E68),
    ),
  ];

  Future<void> _openTemplateEditor(_MessageTemplate template) async {
    final controller = TextEditingController(text: template.message);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppTheme.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              template.title,
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Edit your message before copying:',
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(sheetContext).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Write your message...',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () async {
                  final text = controller.text.trim();
                  if (text.isEmpty) return;
                  await Clipboard.setData(ClipboardData(text: text));
                  if (!sheetContext.mounted) return;
                  Navigator.of(sheetContext).pop();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Message copied to clipboard!'),
                      backgroundColor: AppTheme.primaryPurple,
                    ),
                  );
                },
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copy Message'),
              ),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final preferredCategory = widget.prefs.preferredGiftCategory;
    final filtered = _ideas.where((idea) {
      final occasionMatch = _selectedOccasion == 'All' || idea.occasion == _selectedOccasion;
      final relMatch =
          _selectedRelationship == 'All' || idea.relationship == _selectedRelationship;
      return occasionMatch && relMatch;
    }).toList();

    final categories = filtered.map((e) => e.category).toSet().toList();
    categories.sort((a, b) {
      if (a == preferredCategory) return -1;
      if (b == preferredCategory) return 1;
      return a.compareTo(b);
    });

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text(
            'Ideas',
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Built-in gift suggestions & message templates',
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final o in _occasions)
                ChoiceChip(
                  label: Text(o),
                  selected: _selectedOccasion == o,
                  onSelected: (_) => setState(() => _selectedOccasion = o),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final r in _relationships)
                FilterChip(
                  label: Text(r),
                  selected: _selectedRelationship == r,
                  onSelected: (_) => setState(() => _selectedRelationship = r),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (filtered.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No built-in suggestions match these filters.'),
              ),
            )
          else
            for (final category in categories) ...[
              Text(
                category,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              for (final idea in filtered.where((i) => i.category == category))
                EventCard(
                  title: idea.title,
                  dateLabel: idea.subtitle,
                  daysLeft: idea.category == preferredCategory ? 'Recommended' : 'Suggestion',
                  category: '${idea.occasion} • ${idea.relationship}',
                  icon: idea.icon,
                  pastelColor: idea.pastelColor,
                  iconColor: idea.iconColor,
                ),
              const SizedBox(height: 8),
            ],
          Text(
            'Message Templates',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final template in _templates)
            EventCard(
              title: template.title,
              dateLabel: template.message,
              daysLeft: 'Edit & Copy',
              category: '${template.occasion} • Template',
              icon: Icons.message_outlined,
              pastelColor: template.pastelColor,
              iconColor: template.iconColor,
              onTap: () => _openTemplateEditor(template),
            ),
        ],
      ),
    );
  }
}
