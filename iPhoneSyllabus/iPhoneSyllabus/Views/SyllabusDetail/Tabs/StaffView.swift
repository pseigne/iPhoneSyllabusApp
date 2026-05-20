//
//  StaffView.swift
//  iPhoneSyllabus
//
//  Created by Pierce Seigne on 5/19/26.
//

import SwiftUI
import UIKit
import Contacts
import ContactsUI

struct StaffView: View {
    let syllabus: Syllabus
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if let staffMembers = syllabus.staff, !staffMembers.isEmpty {
                    if !instructors.isEmpty {
                        StaffSection(title: "Professors & Instructors", icon: "graduationcap.fill", staff: instructors)
                    }

                    if !teachingAssistants.isEmpty {
                        StaffSection(title: "Teaching Assistants", icon: "person.2.fill", staff: teachingAssistants)
                    }

                    if !otherStaff.isEmpty {
                        StaffSection(title: "Staff", icon: "person.fill", staff: otherStaff)
                    }
                } else {
                    ContentUnavailableView(
                        "No Staff",
                        systemImage: "person.2",
                        description: Text("This syllabus does not include staff information.")
                    )
                    .padding(.top, 40)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
        }
        .background(AppTheme.screenBackground)
    }

    private var instructors: [Staff] {
        staffMembers.filter { $0.isPrimaryContact }
    }

    private var teachingAssistants: [Staff] {
        staffMembers.filter { $0.isTeachingAssistant }
    }

    private var otherStaff: [Staff] {
        staffMembers.filter { !$0.isPrimaryContact && !$0.isTeachingAssistant }
    }

    private var staffMembers: [Staff] {
        syllabus.staff ?? []
    }
}

private struct StaffSection: View {
    let title: String
    let icon: String
    let staff: [Staff]

    var body: some View {
        CollapsibleSection(title: title, icon: icon) {
            VStack(spacing: 8) {
                ForEach(staff) { person in
                    NavigationLink {
                        StaffDetailView(person: person)
                    } label: {
                        StaffProfileCard(person: person)
                    }
                    .buttonStyle(.plain)
                    .simultaneousGesture(
                        TapGesture().onEnded {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }
                    )
                }
            }
        }
    }
}

private struct StaffProfileCard: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let person: Staff

    var body: some View {
        HStack(alignment: .center, spacing: 11) {
            StaffAvatar(name: person.name, role: person.role, size: 42)

            VStack(alignment: .leading, spacing: 2) {
                Text(person.name ?? "Name Unknown")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                Text(person.role ?? "Staff")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 6)

            contactIndicators

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .pressableCardShadow(radius: 8, x: 0, y: 4)
    }

    @ViewBuilder
    private var contactIndicators: some View {
        HStack(spacing: 6) {
            if person.email?.isEmpty == false {
                ContactIndicatorIcon(icon: "envelope.fill", tint: pageAccentColor)
            }

            if person.officeHours?.isEmpty == false {
                ContactIndicatorIcon(icon: "clock.fill", tint: .orange)
            }
        }
    }
}

private struct StaffDetailView: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    @State private var isShowingContactSheet = false
    let person: Staff

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(spacing: 12) {
                    StaffAvatar(name: person.name, role: person.role, size: 86)

                    VStack(spacing: 4) {
                        Text(person.name ?? "Name Unknown")
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)

                        Text(person.role ?? "Staff")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    isShowingContactSheet = true
                } label: {
                    Label("Add to Contacts", systemImage: "person.crop.circle.badge.plus")
                        .font(.headline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(pageAccentColor)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("Contact")
                        .font(.headline)
                        .padding(.horizontal, 2)

                    VStack(spacing: 0) {
                        DetailRow(icon: "envelope.fill", title: "Email", value: person.email, tint: pageAccentColor)
                        DetailRow(icon: "phone.fill", title: "Phone", value: person.phone, tint: .green)
                        DetailRow(icon: "building.2.fill", title: "Office", value: person.office, tint: .purple)
                        DetailRow(icon: "clock.fill", title: "Office Hours", value: person.officeHours, tint: .orange)
                        DetailRow(icon: "bubble.left.and.bubble.right.fill", title: "Communication", value: person.communicationPreference, tint: .teal)
                    }
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .pressableCardShadow(radius: 12, x: 0, y: 6)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 18)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle(person.name ?? "Profile")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isShowingContactSheet) {
            AddStaffContactView(person: person)
                .ignoresSafeArea()
        }
    }
}

private struct DetailRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let icon: String
    let title: String
    let value: String?
    let tint: Color

    var body: some View {
        if let value, !value.isEmpty {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 30, height: 30)
                    .background(tint.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(value)
                        .font(.body)
                        .foregroundStyle(title == "Email" ? pageAccentColor : Color.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }
            .padding(14)
        }
    }
}

private struct StaffAvatar: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let name: String?
    let role: String?
    var size: CGFloat = 58

    private var initials: String {
        let parts = (name ?? "Staff")
            .split(separator: " ")
            .prefix(2)

        let letters = parts.compactMap { $0.first }.map(String.init).joined()
        return letters.isEmpty ? "S" : letters.uppercased()
    }

    private var symbolName: String {
        let lowercasedRole = role?.lowercased() ?? ""
        if lowercasedRole.contains("professor") || lowercasedRole.contains("instructor") || lowercasedRole.contains("lecturer") {
            return "graduationcap.fill"
        }
        if lowercasedRole.contains("assistant") || lowercasedRole.contains("ta") {
            return "sparkles"
        }
        return "person.fill"
    }

    private var avatarSeed: Int {
        abs((name ?? role ?? "Staff").hashValue)
    }

    private var avatarPalette: [Color] {
        let palettes: [[Color]] = [
            [pageAccentColor, .cyan],
            [.purple, .pink],
            [.orange, .red],
            [.green, .mint],
            [.blue, .indigo],
            [.teal, .blue],
            [.pink, .orange]
        ]
        return palettes[avatarSeed % palettes.count]
    }

    private var avatarSymbol: String {
        let symbols = ["circle.fill", "square.fill", "diamond.fill", "hexagon.fill", "seal.fill"]
        return symbols[avatarSeed % symbols.count]
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ZStack {
                LinearGradient(
                    colors: avatarPalette,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(systemName: avatarSymbol)
                    .font(.system(size: size * 0.78, weight: .bold))
                    .foregroundStyle(.white.opacity(0.16))
                    .offset(x: size * 0.20, y: -size * 0.18)

                Circle()
                    .fill(.white.opacity(0.16))
                    .frame(width: size * 0.58, height: size * 0.58)
                    .offset(x: -size * 0.24, y: size * 0.22)

                Text(initials)
                    .font(size > 70 ? .title.weight(.bold) : .title3.weight(.bold))
                    .foregroundStyle(.white)
            }
            .frame(width: size, height: size)
            .clipShape(Circle())

            Image(systemName: symbolName)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: badgeSize, height: badgeSize)
                .background(Color(UIColor.systemBackground))
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .fill(pageAccentColor)
                        .padding(3)
                        .overlay {
                            Image(systemName: symbolName)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.white)
                        }
                }
        }
        .frame(width: size + 4, height: size + 4)
    }

    private var badgeSize: CGFloat {
        size > 70 ? 28 : 22
    }
}

private struct AddStaffContactView: UIViewControllerRepresentable {
    let person: Staff

    func makeUIViewController(context: Context) -> UINavigationController {
        let controller = CNContactViewController(forNewContact: contact)
        controller.delegate = context.coordinator
        return UINavigationController(rootViewController: controller)
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    private var contact: CNMutableContact {
        let contact = CNMutableContact()
        let nameParts = (person.name ?? "")
            .split(separator: " ")
            .map(String.init)

        if nameParts.count > 1 {
            contact.givenName = nameParts.dropLast().joined(separator: " ")
            contact.familyName = nameParts.last ?? ""
        } else {
            contact.givenName = person.name ?? "Staff"
        }

        if let role = person.role, !role.isEmpty {
            contact.jobTitle = role
        }

        if let email = person.email, !email.isEmpty {
            contact.emailAddresses = [
                CNLabeledValue(label: CNLabelWork, value: email as NSString)
            ]
        }

        if let phone = person.phone, !phone.isEmpty {
            contact.phoneNumbers = [
                CNLabeledValue(label: CNLabelWork, value: CNPhoneNumber(stringValue: phone))
            ]
        }

        if let office = person.office, !office.isEmpty {
            contact.note = "Office: \(office)"
        }

        return contact
    }

    final class Coordinator: NSObject, CNContactViewControllerDelegate {
        func contactViewController(_ viewController: CNContactViewController, didCompleteWith contact: CNContact?) {
            viewController.dismiss(animated: true)
        }
    }
}

private struct StaffProfileRow: View {
    @Environment(\.pageAccentColor) private var pageAccentColor
    let icon: String
    let title: String
    let value: String
    let tint: Color

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 24, height: 24)
                .background(tint.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.subheadline)
                    .foregroundStyle(title == "Email" ? pageAccentColor : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }
}

private struct ContactIndicatorIcon: View {
    let icon: String
    let tint: Color

    var body: some View {
        Image(systemName: icon)
            .font(.caption.weight(.bold))
            .foregroundStyle(tint)
            .frame(width: 26, height: 26)
            .background(tint.opacity(0.12))
            .clipShape(Circle())
    }
}
