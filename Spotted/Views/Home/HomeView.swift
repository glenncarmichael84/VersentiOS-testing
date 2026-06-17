import SwiftUI
import SwiftData
import Charts

struct HomeView: View {
    @Query(sort: \Car.capturedAt, order: .reverse) private var cars: [Car]
    @State private var showAdd = false
    @State private var section: DashboardSection = .stats

    enum DashboardSection: String, CaseIterable, Identifiable {
        case stats = "Stats"
        case badges = "Badges"
        var id: String { rawValue }
    }

    private var stats: HomeStats { HomeStats(cars: cars) }

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
    private let badgeColumns = [GridItem(.adaptive(minimum: 104), spacing: 12)]

    private let heroGradient = LinearGradient(
        colors: [
            Color(red: 0.36, green: 0.82, blue: 1.00),
            Color(red: 0.62, green: 0.52, blue: 1.00),
            Color(red: 1.00, green: 0.48, blue: 0.86)
        ],
        startPoint: .leading, endPoint: .trailing
    )

    var body: some View {
        NavigationStack {
            Group {
                if cars.isEmpty {
                    EmptyStateView(
                        symbol: "chart.bar.xaxis",
                        title: "No stats yet",
                        message: "Spot a few cars and your collection stats will appear here."
                    ) {
                        Button {
                            showAdd = true
                        } label: {
                            Label("Add a Car", systemImage: "camera")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            Picker("View", selection: $section) {
                                ForEach(DashboardSection.allCases) { option in
                                    Text(option.rawValue).tag(option)
                                }
                            }
                            .pickerStyle(.segmented)

                            switch section {
                            case .stats: statsContent
                            case .badges: badgesContent
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        .padding(.bottom, 28)
                    }
                }
            }
            .navigationTitle("My Stats")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add a car")
                }
            }
            .fullScreenCover(isPresented: $showAdd) {
                AddCarFlow()
            }
        }
    }

    // MARK: Stats

    private var statsContent: some View {
        VStack(spacing: 14) {
            heroCard
            grid
            if stats.brandCounts.count > 1 {
                brandChart
            }
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Cars spotted")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("\(stats.total)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundStyle(heroGradient)
                .shadow(color: Color(red: 0.5, green: 0.5, blue: 1.0).opacity(0.35), radius: 10)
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

    // MARK: Badges

    private var badgesContent: some View {
        let badges = BadgeEngine.badges(for: cars)
        let earned = badges.filter(\.isEarned).count
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("\(earned) of \(badges.count) earned", systemImage: "rosette")
                    .font(.headline)
                Spacer()
            }
            LazyVGrid(columns: badgeColumns, spacing: 12) {
                ForEach(badges) { badge in
                    BadgeTile(badge: badge)
                }
            }
        }
    }
}

#Preview {
    HomeView()
        .environment(AppSettings())
        .modelContainer(PreviewData.container)
}
