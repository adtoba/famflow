import 'package:famflow/app/providers.dart';
import 'package:famflow/app/theme_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _upcomingReminders = true;
  bool _newEventAlerts = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.primary.withValues(alpha: 0.10),
              foregroundColor: scheme.primary,
              child: const Icon(Icons.person),
            ),
            title: const Text('Account', style: TextStyle(fontWeight: FontWeight.w800, fontFamily: 'Urbanist')),
            subtitle: Text('Signed in', style: TextStyle(color: scheme.onSurfaceVariant, fontFamily: 'Urbanist')),
            trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Account'),
                  content: const Text('Profile editing will be wired up later.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 14),
        Text('Family', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.group_outlined),
                title: Text(
                  'Invite members', 
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Urbanist',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Share an invite code to add family', 
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFamily: 'Urbanist',
                  ),
                ),
                trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Invite members'),
                      content: const Text('Invite codes will appear here once backend is wired.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
                      ],
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.admin_panel_settings_outlined),
                title: Text(
                  'Permissions', 
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Urbanist',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Parents/guardians have equal permissions', 
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFamily: 'Urbanist',
                  ),
                ),
                onTap: () {},
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),
        Text('Notifications', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                value: _upcomingReminders,
                onChanged: (v) => setState(() => _upcomingReminders = v),
                title: Text(
                  'Upcoming event reminders', 
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Urbanist',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Default: 1 hour before', 
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFamily: 'Urbanist',
                  ),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                value: _newEventAlerts,
                onChanged: (v) => setState(() => _newEventAlerts = v),
                title: Text(
                  'New event added', 
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Urbanist',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Get notified when someone adds an event', 
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFamily: 'Urbanist',
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),
        Text('Appearance', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Card(
          child: RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (mode) {
              if (mode == null) return;
              ref.read(themeModeProvider.notifier).setThemeMode(mode);
            },
            child: Column(
              children: const [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  title: Text('System', style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Urbanist')),
                ),
                Divider(height: 1),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  title: Text('Light', style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Urbanist')),
                ),
                Divider(height: 1),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  title: Text('Dark', style: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Urbanist')),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),
        Card(
          color: scheme.errorContainer,
          child: ListTile(
            leading: Icon(Icons.logout, color: scheme.onErrorContainer),
            title: Text('Sign out', style: TextStyle(fontWeight: FontWeight.w800, color: scheme.onErrorContainer)),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sign out?'),
                  content: const Text('You can sign back in any time.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Sign out')),
                  ],
                ),
              );
              if (ok != true) return;
              await ref.read(authRepositoryProvider).signOut();
            },
          ),
        ),
      ],
    );
  }
}