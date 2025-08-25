import SwiftUI

struct PopularLocationsView: View {
    @Binding var isPresented: Bool
    let popularGeohashes: [(geohash: String, name: String, description: String)]
    let onSelect: (String) -> Void
    @Environment(\.colorScheme) var colorScheme
    @State private var searchText: String = ""
    
    var filteredGeohashes: [(geohash: String, name: String, description: String)] {
        if searchText.isEmpty {
            return popularGeohashes
        }
        return popularGeohashes.filter { location in
            location.name.localizedCaseInsensitiveContains(searchText) ||
            location.geohash.localizedCaseInsensitiveContains(searchText) ||
            location.description.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    // Group locations by category
    var groupedLocations: [(category: String, locations: [(geohash: String, name: String, description: String)])] {
        let filtered = filteredGeohashes
        
        // Define categories
        let countries = filtered.filter { $0.description.contains("Country") || $0.description.contains("Territory") }
        let cities = filtered.filter { $0.description.contains("City") }
        let communities = filtered.filter { $0.description.contains("Community") || $0.description.contains("General") || $0.description.contains("District") }
        
        var groups: [(String, [(geohash: String, name: String, description: String)])] = []
        
        if !countries.isEmpty {
            groups.append(("Countries & Territories", countries))
        }
        if !cities.isEmpty {
            groups.append(("Cities", cities))
        }
        if !communities.isEmpty {
            groups.append(("Communities & Areas", communities))
        }
        
        return groups
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                        .font(.system(size: 14))
                    
                    TextField("search locations...", text: $searchText)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        #endif
                        .font(.system(size: 14, design: .monospaced))
                    
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                                .font(.system(size: 14))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                
                // Info text
                Text("popular geohash locations based on community activity")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                
                // Locations list
                List {
                    ForEach(groupedLocations, id: \.category) { group in
                        Section(header: Text(group.category)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(.secondary)) {
                            ForEach(group.locations, id: \.geohash) { location in
                                Button(action: {
                                    onSelect(location.geohash)
                                }) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack(spacing: 6) {
                                                Text(location.name)
                                                    .font(.system(size: 14, design: .monospaced))
                                                    .foregroundColor(.primary)
                                                
                                                Text("#\(location.geohash)")
                                                    .font(.system(size: 12, design: .monospaced))
                                                    .foregroundColor(standardGreen)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(standardGreen.opacity(0.15))
                                                    .cornerRadius(4)
                                            }
                                            
                                            HStack(spacing: 4) {
                                                Text(location.description)
                                                    .font(.system(size: 11, design: .monospaced))
                                                    .foregroundColor(.secondary)
                                                
                                                Text("• ~\(coverageString(forPrecision: location.geohash.count))")
                                                    .font(.system(size: 11, design: .monospaced))
                                                    .foregroundColor(.secondary)
                                            }
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 12))
                                            .foregroundColor(.secondary)
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    if filteredGeohashes.isEmpty {
                        HStack {
                            Spacer()
                            Text("no locations found")
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(.secondary)
                                .padding(.vertical, 20)
                            Spacer()
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("popular locations")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("close") { isPresented = false }
                        .font(.system(size: 14, design: .monospaced))
                }
            }
            #else
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("close") { isPresented = false }
                        .font(.system(size: 14, design: .monospaced))
                }
            }
            #endif
        }
        #if os(iOS)
        .presentationDetents([.large])
        #endif
    }
    
    // MARK: - Helper functions
    
    private var standardGreen: Color {
        (colorScheme == .dark) ? Color.green : Color(red: 0, green: 0.5, blue: 0)
    }
    
    private func coverageString(forPrecision len: Int) -> String {
        let maxMeters: Double = {
            switch len {
            case 2: return 1_250_000
            case 3: return 156_000
            case 4: return 39_100
            case 5: return 4_890
            case 6: return 1_220
            case 7: return 153
            case 8: return 38.2
            case 9: return 4.77
            case 10: return 1.19
            default:
                if len <= 1 { return 5_000_000 }
                let over = len - 10
                return 1.19 * pow(0.25, Double(over))
            }
        }()
        
        let usesMetric: Bool = {
            if #available(iOS 16.0, macOS 13.0, *) {
                return Locale.current.measurementSystem == .metric
            } else {
                return Locale.current.usesMetricSystem
            }
        }()
        
        if usesMetric {
            let km = maxMeters / 1000.0
            return formatDistance(km) + " km"
        } else {
            let miles = maxMeters / 1609.344
            return formatDistance(miles) + " mi"
        }
    }
    
    private func formatDistance(_ value: Double) -> String {
        if value >= 100 { return String(format: "%.0f", value.rounded()) }
        if value >= 10 { return String(format: "%.1f", value) }
        return String(format: "%.1f", value)
    }
}
