import 'package:flexi_ui/flexi_ui.dart';
import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(
              'Business Insights',
              style: TextStyle(
                fontSize: 24.rw(context).clamp(24, 40),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(FlexiSpacing.m(context)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _HeroBanner(),
                  SizedBox(height: FlexiSpacing.l(context)),
                  Text('Key Metrics', style: FlexiTextStyles.h2(context)),
                  SizedBox(height: FlexiSpacing.s(context)),
                  const _MetricsGrid(),
                  SizedBox(height: FlexiSpacing.xl(context)),
                  Text(
                    'Recent Performance',
                    style: FlexiTextStyles.h2(context),
                  ),
                  SizedBox(height: FlexiSpacing.m(context)),
                  const _PerformanceCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    // Demonstrating FlexiFluid3 for complex stage-based scaling
    final titleSize = const FlexiFluid3(
      mobile: 24,
      tablet: 32,
      desktop: 48,
    ).resolve(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(FlexiSpacing.xl(context)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo, Colors.indigo.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.fr(context)), // Dampened radius
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Flexi UI dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: titleSize,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: FlexiSpacing.xs(context)),
          Text(
            'Resize the window to see the grid and navigation adapt.',
            style: TextStyle(
              color: Colors.white.withAlpha(200),
              fontSize: 16.rw(context).clamp(14, 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid();

  @override
  Widget build(BuildContext context) {
    const metrics = [
      _MetricItem(
        label: 'Revenue',
        value: '\$42.5k',
        icon: Icons.payments,
        color: Colors.green,
      ),
      _MetricItem(
        label: 'Users',
        value: '1.2k',
        icon: Icons.people,
        color: Colors.blue,
      ),
      _MetricItem(
        label: 'Churn',
        value: '2.4%',
        icon: Icons.trending_down,
        color: Colors.red,
      ),
      _MetricItem(
        label: 'Uptime',
        value: '99.9%',
        icon: Icons.cloud_done,
        color: Colors.orange,
      ),
    ];
    final gap = FlexiSpacing.m(context);
    final minWidth = 150.aw(220, context);
    final scale = MediaQuery.textScalerOf(context);
    // Let enlarged text determine card height instead of clipping a fixed grid.
    if (scale.scale(12) > 12 || scale.scale(24) > 24) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final columns =
              ((constraints.maxWidth + gap) /
                      (minWidth * (scale.scale(12) / 12) + gap))
                  .floor()
                  .clamp(1, metrics.length);
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final metric in metrics)
                SizedBox(width: width, child: metric),
            ],
          );
        },
      );
    }
    return FlexiGrid(
      minItemWidth: minWidth,
      spacing: gap,
      childAspectRatio: context.flexi.isMobile ? 1.05 : 1.15,
      children: metrics,
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(FlexiSpacing.m(context)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28.fStroke(context).clamp(24, 40)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18.aw(28, context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PerformanceCard extends StatelessWidget {
  const _PerformanceCard();

  @override
  Widget build(BuildContext context) {
    return ResponsiveCard(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        padding: EdgeInsets.all(FlexiSpacing.l(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                const Text(
                  'Conversion Rate',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '+12.5%',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Mock chart
            SizedBox(
              height: 160.rh(context).clamp(80, 180),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  final height = (index + 2) * 20.0;

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.rw(context).clamp(2, 6),
                      ),
                      child: Container(
                        height: height.rh(context).clamp(40, 180),
                        decoration: BoxDecoration(
                          color: Colors.indigo.withAlpha(100 + (index * 20)),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
