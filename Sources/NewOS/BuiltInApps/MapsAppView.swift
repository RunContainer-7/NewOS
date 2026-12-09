import SwiftUI
import MapKit
import CoreLocation
import Combine

/// The Maps app: a real map, the user's location and a real place search.
struct MapsAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var model = MapsModel()

    var body: some View {
        ZStack(alignment: .top) {
            MapView(controller: model.controller)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                searchBar

                if !model.results.isEmpty {
                    resultsList
                }

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 58)
        }
        .environment(\.colorScheme, .dark)
        .onAppear { model.requestLocation() }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Button {
                os.goHome()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())

            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))

                TextField("Search Maps", text: $model.query)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.words)
                    .disableAutocorrection(true)
                    .onSubmit { model.search() }

                if !model.query.isEmpty {
                    Button {
                        model.query = ""
                        model.results = []
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.4))
                    }
                }

                if model.isSearching {
                    ProgressView().tint(.white)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
            )
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.95)
        )
    }

    private var resultsList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(model.results.indices, id: \.self) { index in
                    let item = model.results[index]
                    Button {
                        model.select(item)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.red)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name ?? "Place")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                if let address = item.placemark.title {
                                    Text(address)
                                        .font(.system(size: 11))
                                        .foregroundColor(.white.opacity(0.5))
                                        .lineLimit(1)
                                }
                            }

                            Spacer()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if index < model.results.count - 1 {
                        Divider().background(Color.white.opacity(0.10))
                    }
                }
            }
        }
        .frame(maxHeight: 250)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
    }
}

// MARK: - Map controller

final class MapController: ObservableObject {
    weak var mapView: MKMapView?

    func focus(on coordinate: CLLocationCoordinate2D, span: MKCoordinateSpan) {
        guard let mapView = mapView else { return }
        let region = MKCoordinateRegion(center: coordinate, span: span)
        mapView.setRegion(region, animated: true)
    }

    func addPin(_ item: MKMapItem) {
        guard let mapView = mapView else { return }
        let annotation = MKPointAnnotation()
        annotation.coordinate = item.placemark.coordinate
        annotation.title = item.name
        mapView.addAnnotation(annotation)
    }
}

// MARK: - Map model

final class MapsModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var query = ""
    @Published var results: [MKMapItem] = []
    @Published var isSearching = false
    @Published var authorization: CLAuthorizationStatus = .notDetermined

    let controller = MapController()

    private let manager = CLLocationManager()
    private var activeSearch: MKLocalSearch?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorization = manager.authorizationStatus
    }

    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
        default:
            break
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        if manager.authorizationStatus == .authorizedWhenInUse ||
            manager.authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        manager.stopUpdatingLocation()
        controller.focus(on: location.coordinate,
                         span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
    }

    func search() {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            results = []
            return
        }

        isSearching = true
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.region = controller.mapView?.region ?? MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 37.3349, longitude: -122.0090),
            span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
        )

        let search = MKLocalSearch(request: request)
        self.activeSearch = search
        search.start { [weak self] response, _ in
            DispatchQueue.main.async {
                self?.isSearching = false
                self?.results = response?.mapItems ?? []
            }
        }
    }

    func select(_ item: MKMapItem) {
        results = []
        query = item.name ?? ""
        controller.focus(on: item.placemark.coordinate,
                         span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01))
        controller.addPin(item)
    }
}

// MARK: - Map view

struct MapView: UIViewRepresentable {
    let controller: MapController

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.showsUserLocation = true
        map.pointOfInterestFilter = .includingAll
        controller.mapView = map
        return map
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {}
}
