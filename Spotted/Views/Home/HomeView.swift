import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    @Query(sort: \Car.capturedAt, order: .reverse) private var cars: [Car]
    @State private var showSettings = false

    private var stats: HomeStats { HomeStats(cars: cars) }

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                if cars.isEmpty {
                    emptyState
                } else {
                    content
                }
            }
            .navigationTitle("Spotted")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }

    private var content: some View {
        VStack(spacing: 14) {
            heroCard
            grid
            if stats.brandCounts.count > 1 {
                brandChart
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 28)
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Cars spotted")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("\(stats.total)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .contentTransition(.numericText())
            Text("\(stats.thisMonth) this month")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 28, padding: 22)
    }

    private var grid: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            StatCard(
                title: "Makes collected",
                value: "\(stats.uniqueMakes)",
                caption: "of \(stats.totalKnownMakes) known",
                systemImage: "checklist"
            )
            if let top = stats.topBrand {
                StatCard(title: "Most spotted", value: top.name, caption: "\(top.count) spotted", logoMake: top.name)
            }
            if let rarest = stats.rarest {
                StatCard(
                    title: "Rarest find",
                    value: rarest.displayMake,
                    caption: rarest.subtitle.isEmpty ? nil : rarest.subtitle,
                    logoMake: rarest.make
                )
            }
            if let location = stats.topLocation {
                StatCard(title: "Top spot", value: location.name, caption: "\(location.count) cars", systemImage: "mappin.and.ellipse", tint: .pink)
            }
            if let oldest = stats.oldestYear {
                StatCard(title: "Oldest", value: String(oldest), systemImage: "clock.arrow.circlepath", tint: .orange)
            }
            if let newest = stats.newestYear {
                StatCard(title: "Newest", value: String(newest), systemImage: "sparkles", tint: .yellow)
            }
        }
    }

    private var brandChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("By brand")
                .font(.headline)
            Chart(Array(stats.brandCounts.prefix(6))) { item in
                BarMark(
                    x: .value("Count", item.count),
                    y: .value("Brand", item.name)
                )
                .foregroundStyle(BrandStyle.color(for: item.name))
                .cornerRadius(6)
                .annotation(position: .trailing) {
                    Text("\(item.count)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .chartXAxis(.hidden)
            .frame(height: CGFloat(min(stats.brandCounts.count, 6)) * 40 + 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No stats yet", systemImage: "chart.bar.xaxis")
        } description: {
            Text("Spot a few cars and your collection stats will appear here.")
        }
        .padding(.top, 80)
    }
}

#Preview {
    HomeView()
        .environment(AppSettings())
        .modelContainer(PreviewData.container)
}
