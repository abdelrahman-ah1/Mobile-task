import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/metal_cubit.dart';
import '../cubit/metal_states.dart';
import '../models/metal_price.dart';
import '../widgets/metal_card.dart';

const _background = Color(0xFF0A0A0B);
const _surface = Color(0xFF141416);
const _goldAccent = Color(0xFFE9B949);
const _silverAccent = Color(0xFFC8CFD8);

class MainScreen extends StatelessWidget {
  const MainScreen({super.key, this.cubit});

  /// Lets a test hand in its own cubit; the app leaves it null.
  final MetalCubit? cubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MetalCubit>(
      create: (context) => (cubit ?? MetalCubit())..loadPrices(),
      child: const _MainView(),
    );
  }
}

class _MainView extends StatelessWidget {
  const _MainView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: RefreshIndicator(
          color: _goldAccent,
          backgroundColor: _surface,
          onRefresh: () => context.read<MetalCubit>().loadPrices(showSpinner: false),
          child: BlocBuilder<MetalCubit, MetalStates>(
            builder: (context, state) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  _Header(updatedAt: _updatedAt(state)),
                  const SizedBox(height: 20),
                  if (state is MetalSuccessState)
                    ..._prices(state)
                  else if (state is MetalErrorState)
                    _ErrorBlock(message: state.message)
                  else
                    const _LoadingBlock(),
                  const SizedBox(height: 22),
                  const _AboutCard(),
                  const SizedBox(height: 18),
                  const _Footer(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  DateTime? _updatedAt(MetalStates state) {
    if (state is MetalSuccessState) return state.gold.updatedAt;
    return null;
  }

  List<Widget> _prices(MetalSuccessState state) {
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: MetalCard(
              name: 'GOLD',
              asset: 'assets/gold.png',
              accent: _goldAccent,
              price: state.gold,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetalCard(
              name: 'SILVER',
              asset: 'assets/silver.png',
              accent: _silverAccent,
              price: state.silver,
            ),
          ),
        ],
      ),
      const SizedBox(height: 22),
      _GramPrices(gold: state.gold, silver: state.silver),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({this.updatedAt});

  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final subtitle = updatedAt == null
        ? 'Live from the market'
        : 'Updated ${_time(updatedAt!)}';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TODAY PRICE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => context.read<MetalCubit>().loadPrices(),
          style: IconButton.styleFrom(
            backgroundColor: _surface,
            shape: const CircleBorder(),
          ),
          icon: const Icon(Icons.refresh, color: Colors.white70, size: 20),
        ),
      ],
    );
  }

  String _time(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _GramPrices extends StatelessWidget {
  const _GramPrices({required this.gold, required this.silver});

  final MetalPrice gold;
  final MetalPrice silver;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (final purity in const ['24K', '21K', '18K']) {
      final value = gold.gramPrices[purity];
      if (value == null) continue;
      rows.add(_GramRow(label: 'Gold $purity · gram', value: value));
    }
    final silverGram = silver.gramPrices['24K'];
    if (silverGram != null) {
      rows.add(_GramRow(label: 'Silver · gram', value: silverGram));
    }
    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PER GRAM',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF232326)),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                rows[i],
                if (i != rows.length - 1)
                  const Divider(height: 1, color: Color(0xFF232326)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GramRow extends StatelessWidget {
  const _GramRow({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
            ),
          ),
          Text(
            '${formatMoney(value)} USD',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingBlock extends StatelessWidget {
  const _LoadingBlock();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 320,
      child: Center(child: CircularProgressIndicator(color: _goldAccent)),
    );
  }
}

class _ErrorBlock extends StatelessWidget {
  const _ErrorBlock({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF232326)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off, color: _goldAccent, size: 36),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _goldAccent,
              foregroundColor: Colors.black,
            ),
            onPressed: () => context.read<MetalCubit>().loadPrices(),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF232326)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ABOUT',
            style: TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Gold and silver prices are quoted per troy ounce (31.1035 g) '
            'and converted to grams by purity. GoldAPI.io is used when a token '
            'is configured, otherwise a free key-less source.',
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Prices in USD. Pull down or tap refresh to update.',
        style: TextStyle(color: Color(0xFF4B5563), fontSize: 11),
      ),
    );
  }
}
