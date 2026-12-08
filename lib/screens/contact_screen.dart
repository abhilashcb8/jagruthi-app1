import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/store.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/branded_scaffold.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});
  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  String _vetName = '', _vetPhone = '';

  @override
  void initState() {
    super.initState();
    LocalStore.vet().then((v) => setState(() {
          _vetName = v.$1;
          _vetPhone = v.$2;
        }));
  }

  Future<void> _open(Uri primary, [Uri? fallback]) async {
    var ok = false;
    try {
      ok = await launchUrl(primary, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && fallback != null) {
      try {
        ok = await launchUrl(fallback, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('cantOpen'))));
    }
  }

  // Maps opens centred on the user's own location; the app itself never reads location.
  void _nearbyVets() => _open(
        Uri.parse('geo:0,0?q=${Uri.encodeComponent('veterinary hospital')}'),
        Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('veterinary hospital near me')}'),
      );

  void _college() => _open(
        Uri.parse('geo:0,0?q=${Uri.encodeComponent('Veterinary College Bidar')}'),
        Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('Veterinary College Bidar')}'),
      );

  void _call(String number) => _open(Uri(scheme: 'tel', path: number));

  Future<void> _editVet() async {
    final name = TextEditingController(text: _vetName);
    final phone = TextEditingController(text: _vetPhone);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(tr('myVet'), style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
              controller: name,
              decoration: InputDecoration(labelText: tr('vetName'), border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: tr('vetPhone'), border: const OutlineInputBorder())),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('save'))),
        ]),
      ),
    );
    if (saved == true) {
      await LocalStore.saveVet(name.text.trim(), phone.text.trim());
      setState(() {
        _vetName = name.text.trim();
        _vetPhone = phone.text.trim();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BrandedScaffold(
      showBack: true,
      subtitle: tr('contactDoctor'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          _BigAction(
            color: AppColors.coral,
            icon: Icons.call_rounded,
            title: tr('helpline'),
            subtitle: tr('helplineSub'),
            trailing: '1962',
            onTap: () => _call('1962'),
          ),
          const SizedBox(height: 12),
          _BigAction(
            color: AppColors.sky,
            icon: Icons.map_rounded,
            title: tr('nearbyVets'),
            subtitle: tr('nearbyVetsSub'),
            onTap: _nearbyVets,
          ),
          const SizedBox(height: 12),
          _BigAction(
            color: AppColors.navy,
            icon: Icons.school_rounded,
            title: tr('collegeContact'),
            subtitle: tr('collegeContactSub'),
            onTap: _college,
          ),
          const SizedBox(height: 20),
          SectionCard(
            title: tr('myVet'),
            icon: Icons.person_rounded,
            accent: AppColors.green,
            child: _vetPhone.isEmpty
                ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(tr('myVetEmpty'), style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                        onPressed: _editVet, icon: const Icon(Icons.add_rounded), label: Text(tr('save'))),
                  ])
                : Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_vetName.isEmpty ? tr('myVet') : _vetName,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(_vetPhone, style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                    IconButton(onPressed: _editVet, icon: const Icon(Icons.edit_rounded, color: AppColors.muted)),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(96, 48), backgroundColor: AppColors.green),
                      onPressed: () => _call(_vetPhone),
                      icon: const Icon(Icons.call_rounded),
                      label: Text(tr('call')),
                    ),
                  ]),
          ),
          const SizedBox(height: 16),
          Text(tr('disclaimer'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _BigAction extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title, subtitle;
  final String? trailing;
  final VoidCallback onTap;
  const _BigAction(
      {required this.color, required this.icon, required this.title, required this.subtitle, this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            if (trailing != null)
              Text(trailing!, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color))
            else
              Icon(Icons.chevron_right_rounded, color: color),
          ]),
        ),
      ),
    );
  }
}
