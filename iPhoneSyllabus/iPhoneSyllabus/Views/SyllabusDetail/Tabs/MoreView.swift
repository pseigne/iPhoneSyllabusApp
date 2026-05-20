//
//  MoreView.swift
//  iPhoneSyllabus
//
//  Created by Codex on 5/20/26.
//

import SwiftUI

struct MoreView: View {
    let syllabus: Syllabus

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let policies = syllabus.policies, !policies.isEmpty {
                    PoliciesSection(policies: policies)
                }

                if let resources = syllabus.resources, !resources.isEmpty {
                    ResourcesSection(resources: resources)
                }

                if hasNoMoreContent {
                    ContentUnavailableView(
                        "No More Details",
                        systemImage: "ellipsis.circle",
                        description: Text("This syllabus does not include policies or resources.")
                    )
                    .padding(.top, 40)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
        }
        .background(AppTheme.screenBackground)
    }

    private var hasNoMoreContent: Bool {
        (syllabus.policies?.isEmpty ?? true) &&
        (syllabus.resources?.isEmpty ?? true)
    }
}

private struct PoliciesSection: View {
    let policies: [Policy]

    var body: some View {
        CardView(title: "Policies", icon: "checkmark.shield.fill") {
            VStack(spacing: 10) {
                ForEach(policies) { policy in
                    PolicyRow(policy: policy)
                }
            }
        }
    }
}

private struct PolicyRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    @State private var isExpanded = false
    let policy: Policy

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.snappy(duration: 0.22)) {
                isExpanded.toggle()
            }
        } label: {
            VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text(policy.policyName ?? "Policy")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 8)

                ExpansionIndicator(isExpanded: isExpanded)
            }

                if isExpanded {
                    Text(policy.summary?.isEmpty == false ? policy.summary ?? "" : "No policy details were included in this syllabus.")
                        .font(.body)
                        .foregroundStyle(.primary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .pressableCardShadow(radius: 10, x: 0, y: 5)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(policy.policyName ?? "Policy"). Tap to \(isExpanded ? "collapse" : "expand").")
    }
}

private struct PolicyDetailView: View {
    let policy: Policy

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(policy.policyName ?? "Policy")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(policy.summary?.isEmpty == false ? policy.summary ?? "" : "No policy details were included in this syllabus.")
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .pressableCardShadow(radius: 14, x: 0, y: 7)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 18)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Policy")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ResourcesSection: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let resources: [Resource]

    var body: some View {
        CardView(title: "Resources", icon: "books.vertical.fill") {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(categories) { category in
                    VStack(alignment: .leading, spacing: 8) {
                        Label(category.name, systemImage: category.icon)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(pageAccentColor)
                            .textCase(.uppercase)

                        VStack(spacing: 7) {
                            ForEach(category.resources) { resource in
                                ResourceRow(resource: resource)
                            }
                        }
                    }
                }
            }
        }
    }

    private var categories: [ResourceCategory] {
        Dictionary(grouping: resources) { resource in
            Self.categoryName(for: resource.resourceType)
        }
        .map { name, resources in
            ResourceCategory(
                name: name,
                icon: Self.categoryIcon(for: name),
                resources: resources.sorted { ($0.name ?? "") < ($1.name ?? "") }
            )
        }
        .sorted { $0.name < $1.name }
    }

    private static func categoryName(for type: String?) -> String {
        let trimmed = type?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? "Other" : trimmed.capitalized
    }

    private static func categoryIcon(for name: String) -> String {
        switch name.lowercased() {
        case let type where type.contains("book"):
            return "book.closed.fill"
        case let type where type.contains("software"):
            return "desktopcomputer"
        case let type where type.contains("platform"):
            return "rectangle.connected.to.line.below"
        case let type where type.contains("website"):
            return "safari.fill"
        default:
            return "link"
        }
    }
}

private struct ResourceCategory: Identifiable {
    let name: String
    let icon: String
    let resources: [Resource]

    var id: String { name }
}

private struct ResourceRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    @State private var isExpanded = false
    let resource: Resource

    private var resourceURL: URL? {
        guard let link = resource.link, !link.isEmpty else {
            return nil
        }
        return URL(string: link)
    }

    var body: some View {
        rowContent
    }

    private var rowContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.snappy(duration: 0.22)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(alignment: .center, spacing: 10) {
                    Image(systemName: resourceIcon)
                        .font(.callout.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 22, height: 22)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(resource.name ?? "Resource")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 0)

                    ExpansionIndicator(isExpanded: isExpanded)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: 10) {
                    ResourceInlineField(title: "Type", value: resource.resourceType?.capitalized)
                    ResourceInlineField(title: "ISBN", value: resource.isbn)
                    ResourceInlineField(title: "Details", value: resource.details)
                    ResourceInlineField(title: "Link", value: resource.link)

                    if let resourceURL {
                        Link(destination: resourceURL) {
                            Label("Open Resource", systemImage: "arrow.up.right")
                                .font(.subheadline.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 11)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.white)
                        .background(pageAccentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .pressableCardShadow(radius: 8, x: 0, y: 4)
    }

    private var resourceIcon: String {
        switch resource.resourceType?.lowercased() {
        case let type? where type.contains("book"):
            return "book.closed.fill"
        case let type? where type.contains("software"):
            return "desktopcomputer"
        case let type? where type.contains("platform"):
            return "rectangle.connected.to.line.below"
        case let type? where type.contains("website"):
            return "safari.fill"
        default:
            return "link"
        }
    }
}

private struct ResourceInlineField: View {
    let title: String
    let value: String?

    var body: some View {
        if let value, !value.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct ResourceDetailView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let resource: Resource

    private var resourceURL: URL? {
        guard let link = resource.link, !link.isEmpty else {
            return nil
        }
        return URL(string: link)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: resourceIcon)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(pageAccentColor)
                        .frame(width: 24, height: 24)

                    Text(resource.name ?? "Resource")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                ResourceDetailField(title: "Type", value: resource.resourceType?.capitalized)
                ResourceDetailField(title: "ISBN", value: resource.isbn)
                ResourceDetailField(title: "Details", value: resource.details)
                ResourceDetailField(title: "Link", value: resource.link)

                if let resourceURL {
                    Link(destination: resourceURL) {
                        Label("Open Resource", systemImage: "arrow.up.right")
                            .font(.headline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .background(pageAccentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 18)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Resource")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var resourceIcon: String {
        switch resource.resourceType?.lowercased() {
        case let type? where type.contains("book"):
            return "book.closed.fill"
        case let type? where type.contains("software"):
            return "desktopcomputer"
        case let type? where type.contains("platform"):
            return "rectangle.connected.to.line.below"
        case let type? where type.contains("website"):
            return "safari.fill"
        default:
            return "link"
        }
    }
}

private struct ResourceDetailField: View {
    let title: String
    let value: String?

    var body: some View {
        if let value, !value.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .pressableCardShadow(radius: 8, x: 0, y: 4)
        }
    }
}

#if DEBUG
struct MoreView_Previews: PreviewProvider {
    static var previews: some View {
        if let mockSyllabus = loadLocalSyllabus(named: "cs571") {
            MoreView(syllabus: mockSyllabus)
        } else {
            Text("Could not load mock data.")
        }
    }
}
#endif
