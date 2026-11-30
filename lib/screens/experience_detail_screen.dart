import 'package:material_ui/material_ui.dart';
import 'package:myportfolio_mobile/config.dart';
import 'package:myportfolio_mobile/models/experience.dart';
import 'package:myportfolio_mobile/services/api_client.dart';
import 'package:myportfolio_mobile/services/auth_state.dart';
import 'package:myportfolio_mobile/theme/app_theme.dart';
import 'package:myportfolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ExperienceDetailScreen extends StatefulWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  @override
  State<ExperienceDetailScreen> createState() => _ExperienceDetailScreenState();
}

class _ExperienceDetailScreenState extends State<ExperienceDetailScreen> {
  late Experience _experience;
  bool _isStarring = false;

  @override
  void initState() {
    super.initState();
    _experience = widget.experience;
  }

  String _resolveImageUrl(String url) {
    if (url.startsWith('/')) {
      return '$apiBaseUrl$url';
    }
    return url;
  }

  Future<void> _handleToggleStar() async {
    if (_isStarring || _experience.id == null) return;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() => _isStarring = true);
    try {
      final apiClient = context.read<ApiClient>();
      final updated = await apiClient.toggleExperienceStar(
        _experience.id!,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _experience = updated;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui star (${e.statusCode})')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terjadi kesalahan jaringan.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isStarring = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final period =
        _experience.endedAt != null && _experience.endedAt!.isNotEmpty
        ? '${_experience.startedAt} - ${_experience.endedAt}'
        : '${_experience.startedAt} - Present';

    return Scaffold(
      appBar: AppBar(title: Text(_experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_experience.thumbnail.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _resolveImageUrl(_experience.thumbnail),
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 120,
                    color: AppColors.surface,
                    alignment: Alignment.center,
                    child: const Text('Gagal memuat gambar pengalaman'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    _experience.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _isStarring ? null : _handleToggleStar,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _experience.isStarred
                        ? AppColors.pastelYellow
                        : AppColors.surface,
                    foregroundColor: _experience.isStarred
                        ? AppColors.textDark
                        : AppColors.textLight,
                    side: BorderSide(
                      color: _experience.isStarred
                          ? AppColors.pastelYellow
                          : Colors.white24,
                    ),
                  ),
                  icon: Icon(
                    _experience.isStarred ? Icons.star : Icons.star_border,
                    size: 20,
                  ),
                  label: Text('${_experience.starCount}'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _experience.role,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.pastelBlue,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_experience.category.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.pastelBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _experience.category,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Text(
                    period,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (_experience.starredByNames.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Starred by: ${_experience.starredByNames}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Deskripsi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              _experience.description,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
