import SwiftUI

/// Me → My Development Goals: up to three goals the training leans towards.
struct StrugglesSheet: View {
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selected = Struggles.selected

    var body: some View {
        StepScaffold(
            title: "My Development Goals",
            subtitle: tr("Pick up to \(Struggles.maximum). Your training leans towards them."),
            onClose: { dismiss() },
            onConfirm: {
                Struggles.selected = selected
                onSaved()
                dismiss()
            }
        ) {
            VStack(spacing: Space.s) {
                ForEach(Struggle.allCases) { struggle in
                    let isOn = selected.contains(struggle)
                    Button {
                        if isOn {
                            selected.removeAll { $0 == struggle }
                        } else if selected.count < Struggles.maximum {
                            selected.append(struggle)
                        }
                    } label: {
                        OptionRow(title: struggle.title, subtitle: isOn ? struggle.whatChanges : nil,
                                  systemImage: struggle.systemImage, isSelected: isOn)
                    }
                    .buttonStyle(.pressable)
                    .opacity(!isOn && selected.count >= Struggles.maximum ? 0.45 : 1)
                }
            }
            if selected.count >= Struggles.maximum {
                Text(tr("That's \(Struggles.maximum). Tap one to swap it."))
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
    }
}
