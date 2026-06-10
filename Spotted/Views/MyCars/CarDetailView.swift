import SwiftUI
import UIKit
import MapKit

struct CarDetailView: View {
    @Bindable var car: Car

    @Environment(AppSettings.self) private var settings
    @State private var factState: FactState = .idle
    @State private var showEdit = false

    enum FactState: Equatable {
        case idle, loading, loaded(String), failed(String)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                photoCarousel
                header
                funFactCard
                mapCard
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
        .navigationTitle(car.displayMake)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showEdit = true }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditCarView(car: car) { showEdit = false }
        }
        .task(id: car.persistentModelID) {
            await loadFact()
        }
    }

    // MARK: Carousel

    private var photoCarousel: some View {
        let photos = car.orderedPhotos
        return Group {
            if photos.isEmpty {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(BrandStyle.color(for: car.make).opacity(0.15))
                    .frame(height: 280)
                    .overlay(
                        Image(systemName: "car.fill")
                            .font(.system(size: 54))
                            .foregroundStyle(BrandStyle.color(for: car.make))
                    )
            } else {
                TabView {
                    ForEach(photos) { photo in
                        if let data = photo.imageData, let image = UIImage(data: data) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .clipped()
                        }
                    }
                }
                .frame(height: 300)
                .tabViewStyle(.page)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            BrandLogoView(make: car.make, size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(car.displayMake)
                    .font(.title2.weight(.bold))
                if !car.subtitle.isEmpty {
                    Text(car.subtitle)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
    }

    // MARK: Fun fact

    @ViewBuilder
    private var funFactCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Did you know?", systemImage: "lightbulb.fill")
                .font(.headline)
                .foregroundStyle(.tint)
            switch factState {
            case .idle:
                Text("Add a Claude API key in Settings to see a fact about this car.")
                    .foregroundStyle(.secondary)
            case .loading:
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Finding something interesting…").foregroundStyle(.secondary)
                }
            case .loaded(let fact):
                Text(fact)
            case .failed(let message):
                Text(message).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    // MARK: Map

    @ViewBuilder
    private var mapCard: some View {
        if car.hasCoordinate, let lat = car.latitude, let lon = car.longitude {
            let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            VStack(alignment: .leading, spacing: 10) {
                Label(car.locationText ?? "Spotted here", systemImage: "mappin.and.ellipse")
                    .font(.headline)
                Map(initialPosition: .region(
                    MKCoordinateRegion(
                        center: coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                    )
                )) {
                    Marker(car.displayMake, coordinate: coordinate)
                        .tint(BrandStyle.color(for: car.make))
                }
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else if let location = car.locationText, !location.isEmpty {
            Label(location, systemImage: "mappin.and.ellipse")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard()
        }
    }

    // MARK: Loading

    private func loadFact() async {
        if let stored = car.funFact, !stored.isEmpty {
            factState = .loaded(stored)
            return
        }
        guard let make = car.make, !make.isEmpty, settings.hasAPIKey else {
            factState = .idle
            return
        }
        factState = .loading
        do {
            let fact = try await ClaudeClient.shared.funFact(make: make, model: car.model, year: car.year)
            car.funFact = fact
            factState = .loaded(fact)
        } catch {
            factState = .failed(error.localizedDescription)
        }
    }
}
