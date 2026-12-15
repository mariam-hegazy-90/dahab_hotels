import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/hotel.dart';
import '../providers/api_providers.dart';
import '../router/routes.dart';
import '../services/question_assistant.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/hotel_photo.dart';
import '../widgets/state_views.dart';

/// The question screen: she types a sentence, the app reads it with simple
/// word lists (no API, works offline) and shows the places that fit.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  static const List<String> _examples = <String>[
    'مكان رخيص قريب من البحر',
    'cheap place with a pool',
    'فندق في المشربة',
    'مركز غوص',
  ];

  final TextEditingController _controller = TextEditingController();
  AssistantAnswer? _answer;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _ask(List<Hotel> hotels) {
    final question = _controller.text.trim();
    if (question.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _answer = askAssistant(question, hotels));
  }

  void _askExample(String example, List<Hotel> hotels) {
    _controller.text = example;
    _ask(hotels);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('اسألي عن مكان')),
      body: SafeArea(
        // The screen speaks Arabic, so the whole body reads right to left.
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: catalog.when(
            loading: () => const LoadingView(message: 'بنجهز الأماكن...'),
            error: (error, stackTrace) => ErrorView(
              message: error.toString(),
              onRetry: () => ref.invalidate(catalogProvider),
            ),
            data: (result) => _buildBody(result.hotels),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Hotel> hotels) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _controller,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _ask(hotels),
                decoration: InputDecoration(
                  hintText: 'مكان رخيص قريب من البحر',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GradientButton(
                label: 'دوّري',
                icon: Icons.auto_awesome,
                onPressed: () => _ask(hotels),
              ),
              const SizedBox(height: 10),
              _buildExamples(hotels),
            ],
          ),
        ),
        Expanded(child: _buildAnswer()),
      ],
    );
  }

  Widget _buildExamples(List<Hotel> hotels) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _examples
          .map(
            (example) => ActionChip(
              label: Text(example, style: AppTextStyles.label),
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: const BorderSide(color: AppColors.placeholder),
              ),
              onPressed: () => _askExample(example, hotels),
            ),
          )
          .toList(),
    );
  }

  Widget _buildAnswer() {
    final answer = _answer;
    if (answer == null) {
      return const EmptyView(
        icon: Icons.auto_awesome,
        message: 'اكتبي طلبك فوق وأنا أدور في الـ35 مكان.\n'
            'مثال: مكان رخيص قريب من البحر.',
      );
    }

    if (answer.isEmpty) {
      final summary = answer.intent.summary;
      return EmptyView(
        icon: Icons.search_off,
        message: summary.isEmpty
            ? 'مش فاهمة الطلب. جربي: مكان رخيص قريب من البحر، أو فندق فيه مسبح.'
            : 'فهمت: $summary\nبس مفيش مكان مطابق. جربي كلمة أوسع.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: answer.matches.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'فهمت: ${answer.intent.summary}',
              style: AppTextStyles.caption,
            ),
          );
        }
        return _ResultCard(match: answer.matches[index - 1]);
      },
    );
  }
}

/// One place that answers the question, with the reason under its name.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.match});

  final AssistantMatch match;

  @override
  Widget build(BuildContext context) {
    final hotel = match.hotel;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.pushNamed(AppRoutes.detailsName, extra: hotel),
        child: Row(
          children: <Widget>[
            HotelPhoto(
              path: hotel.image,
              width: 76,
              height: 76,
              borderRadius: 14,
              iconSize: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    hotel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    match.reason,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.brand,
                    ),
                  ),
                  if (hotel.priceRange != null)
                    Text(
                      hotel.priceRange!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.price,
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
