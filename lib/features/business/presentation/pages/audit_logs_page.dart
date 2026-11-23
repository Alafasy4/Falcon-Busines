import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/business_provider.dart';
import '../../domain/models/audit_log.dart';

class AuditLogsPage extends ConsumerWidget {
  const AuditLogsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(auditLogsProvider(100));

    return Scaffold(
      backgroundColor: const Color(0xFF0B1F3A),
      appBar: AppBar(
        title: const Text('Kumbukumbu za Matukio', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF12294F),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: logsAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return const Center(
              child: Text(
                'Hakuna kumbukumbu zilizopatikana.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(auditLogsProvider(100).future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              separatorBuilder: (context, index) => const Divider(color: Colors.white10, height: 32),
              itemBuilder: (context, index) {
                final log = logs[index];
                return _AuditLogTile(log: log);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF4FD8B0))),
        error: (e, st) => Center(
          child: Text(
            'Error: $e',
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
    );
  }
}

class _AuditLogTile extends StatelessWidget {
  final AuditLog log;

  const _AuditLogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF12294F),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ActionBadge(action: log.action),
              const SizedBox(width: 8),
              Text(
                dateFormat.format(log.createdAt),
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
              const Spacer(),
              Text(
                log.userFullName ?? 'Unknown User',
                style: const TextStyle(
                  color: Color(0xFF4FD8B0),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _getLogDescription(log),
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
          ),
          if (log.details != null && log.details!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(8),
              ),
              width: double.infinity,
              child: Text(
                _formatDetails(log.details!),
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDetails(Map<String, dynamic> details) {
    return details.entries.map((e) => '${e.key}: ${e.value}').join('\n');
  }

  String _getLogDescription(AuditLog log) {
    switch (log.action) {
      case AuditAction.createProduct:
        return 'Bidhaa mpya imeundwa: ${log.details?['name'] ?? 'Bidhaa'}';
      case AuditAction.updateProduct:
        return 'Bidhaa imesasishwa: ${log.details?['name'] ?? 'Bidhaa'}';
      case AuditAction.deleteProduct:
        return 'Bidhaa imefutwa';
      case AuditAction.adjustStock:
        return 'Stoki imerekebishwa: ${log.details?['name'] ?? 'Bidhaa'} (${log.details?['quantity']} ${log.details?['type']})';
      case AuditAction.bulkImportProducts:
        return 'Bidhaa ${log.details?['count']} zimeingizwa (CSV)';
      case AuditAction.updateBusinessSettings:
        return 'Mipangilio ya biashara imesasishwa';
      case AuditAction.updateMemberRole:
        final action = log.details?['action'] ?? 'imesasishwa';
        final targetInfo = log.details?['email'] ?? 'Mwanachama';
        return 'Jukumu la $targetInfo $action: ${log.details?['role']}';
      case AuditAction.removeMember:
        return 'Mwanachama ameondolewa';
      case AuditAction.processSale:
        final amount = log.details?['payable_amount'] ?? '0';
        return 'Mauzo yamefanyika - TZS $amount';
      case AuditAction.cancelSale:
        return 'Mauzo yamefutwa';
      default:
        return 'Kitendo cha ${log.action.name} kimefanyika';
    }
  }
}

class _ActionBadge extends StatelessWidget {
  final AuditAction action;

  const _ActionBadge({required this.action});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (action) {
      case AuditAction.createProduct:
      case AuditAction.processSale:
      case AuditAction.bulkImportProducts:
        color = Colors.greenAccent;
        break;
      case AuditAction.deleteProduct:
      case AuditAction.removeMember:
      case AuditAction.cancelSale:
        color = Colors.redAccent;
        break;
      case AuditAction.adjustStock:
      case AuditAction.updateProduct:
      case AuditAction.updateMemberRole:
      case AuditAction.updateBusinessSettings:
        color = Colors.orangeAccent;
        break;
      default:
        color = Colors.blueAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        action.name.replaceAll(RegExp(r'(?=[A-Z])'), ' ').toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }
}
