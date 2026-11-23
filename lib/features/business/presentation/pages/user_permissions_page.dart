import '../../../../core/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../providers/auth/auth_provider.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../providers/business_provider.dart';
import '../../domain/models/business_member.dart';

class UserPermissionsPage extends ConsumerWidget {
  const UserPermissionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(businessMembersProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Watumiaji na Ruhusa', style: AppTextStyles.titleMedium),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => _showAddMemberDialog(context, ref),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: membersAsync.when(
        data: (members) {
          if (members.isEmpty) {
            return Center(
              child: Text(
                'Hakuna watumiaji waliopatikana.',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            itemCount: members.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final member = members[index];
              return _MemberCard(member: member, isAdmin: isAdmin);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Hitilafu: $e', style: const TextStyle(color: AppColors.error))),
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context, WidgetRef ref) {
    final emailController = TextEditingController();
    String selectedRole = 'staff';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            top: 24,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ongeza Mtumiaji Mpya', style: AppTextStyles.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Weka barua pepe ya mfanyakazi ili kumkaribisha.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: emailController,
                style: AppTextStyles.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Email ya Mtumiaji',
                  labelStyle: AppTextStyles.bodyMedium,
                  hintText: 'mgeni@FalconBusiness.co.tz',
                  prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedRole,
                dropdownColor: AppColors.surfaceElevated,
                style: AppTextStyles.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Ruhusa (Role)',
                  labelStyle: AppTextStyles.bodyMedium,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: const [
                  DropdownMenuItem(value: 'owner', child: Text('Mmiliki (Owner)')),
                  DropdownMenuItem(value: 'manager', child: Text('Meneja (Manager)')),
                  DropdownMenuItem(value: 'staff', child: Text('Muuzaji (Staff)')),
                ],
                onChanged: (val) => setState(() => selectedRole = val!),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Tuma Mwaliko',
                onPressed: () async {
                  if (emailController.text.isEmpty) return;
                  try {
                    await ref.read(businessMembersControllerProvider).addMember(
                          emailController.text.trim(),
                          selectedRole,
                        );
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberCard extends ConsumerWidget {
  final BusinessMember member;
  final bool isAdmin;

  const _MemberCard({required this.member, required this.isAdmin});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserId = ref.watch(currentUserProvider)?.id;
    final isMe = member.userId == currentUserId;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _getRoleColor(member.role).withValues(alpha: 0.3), width: 1.5),
            ),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: _getRoleColor(member.role).withValues(alpha: 0.1),
              child: Text(
                member.fullName?.substring(0, 1).toUpperCase() ?? 'U',
                style: TextStyle(color: _getRoleColor(member.role), fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      member.fullName ?? 'Mtumiaji Mpya',
                      style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'WEWE',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  member.email ?? '',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                _RoleBadge(role: member.role),
              ],
            ),
          ),
          if (isAdmin && !isMe)
            IconButton(
              icon: const Icon(Icons.more_horiz_rounded, color: AppColors.textSecondary),
              onPressed: () => _showMemberOptions(context, ref),
            ),
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'owner':
        return const Color(0xFFA855F7); // Purple-500
      case 'manager':
        return AppColors.primary;
      default:
        return AppColors.textSecondary;
    }
  }

  void _showMemberOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: AppColors.primary),
              title: Text('Badili Ruhusa (Role)', style: AppTextStyles.bodyLarge),
              onTap: () {
                Navigator.pop(context);
                _showChangeRoleDialog(context, ref);
              },
            ),
            const Divider(color: AppColors.divider),
            ListTile(
              leading: const Icon(Icons.person_remove_rounded, color: AppColors.error),
              title: Text('Ondoa Mtumiaji', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                _confirmRemove(context, ref);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showChangeRoleDialog(BuildContext context, WidgetRef ref) {
    String selectedRole = member.role;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Badili Ruhusa', style: AppTextStyles.titleMedium),
        content: StatefulBuilder(
          builder: (context, setState) => DropdownButtonFormField<String>(
            initialValue: selectedRole,
            dropdownColor: AppColors.surfaceElevated,
            style: AppTextStyles.bodyLarge,
            decoration: InputDecoration(
              labelText: 'Ruhusa Mpya',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: const [
              DropdownMenuItem(value: 'owner', child: Text('Mmiliki (Owner)')),
              DropdownMenuItem(value: 'manager', child: Text('Meneja (Manager)')),
              DropdownMenuItem(value: 'staff', child: Text('Muuzaji (Staff)')),
            ],
            onChanged: (val) => setState(() => selectedRole = val!),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Ghairi', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(businessMembersControllerProvider).updateRole(member.id, selectedRole);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Hifadhi', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmRemove(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Ondoa Mtumiaji', style: AppTextStyles.titleMedium),
        content: Text(
          'Je, una uhakika unataka kumwondoa ${member.fullName ?? 'mtumiaji huyu'} kutoka kwenye biashara yako?',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Ghairi', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(businessMembersControllerProvider).removeMember(member.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ondoa Sasa', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (role) {
      case 'owner':
        color = const Color(0xFFA855F7);
        label = 'MMILIKI';
        break;
      case 'manager':
        color = AppColors.primary;
        label = 'MENEJA';
        break;
      default:
        color = AppColors.textSecondary;
        label = 'MUUZAJI';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}


