import SwiftUI

struct TimerPopoverView: View {
    @ObservedObject var model: TimerModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if model.showsSettings {
                settingsContent
            } else {
                timerContent
            }
        }
        .padding(20)
        .frame(width: 330, height: 435, alignment: .topLeading)
        .background(Color(red: 0.105, green: 0.11, blue: 0.14))
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("STICKY")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .tracking(2.2)
                .foregroundStyle(.white)
            Rectangle()
                .fill(Color(nsColor: model.selectedColor))
                .frame(width: 28, height: 3)
                .padding(.leading, -66)
                .padding(.top, 25)
            Spacer()
            Button {
                withAnimation(.easeInOut(duration: 0.18)) { model.showsSettings.toggle() }
            } label: {
                Image(systemName: model.showsSettings ? "xmark" : "slider.horizontal.3")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.82))
                    .frame(width: 30, height: 30)
                    .background(Color.white.opacity(0.08), in: Circle())
            }
            .buttonStyle(.plain)
            .help(model.showsSettings ? "Close settings" : "Settings")
        }
        .padding(.bottom, 18)
    }

    private var timerContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(model.formattedRemainingTime())
                .font(.system(size: 56, weight: .light, design: .rounded).monospacedDigit())
                .foregroundStyle(Color.white.opacity(0.96))
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 13)

            scaleBar
                .frame(height: 51)
                .padding(.bottom, 11)

            Text("DURATION")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1.4)
                .foregroundStyle(Color.white.opacity(0.48))
                .padding(.bottom, 8)

            HStack(spacing: 6) {
                ForEach(TimerModel.presets, id: \.self) { minutes in
                    Button {
                        model.selectPreset(minutes: minutes)
                    } label: {
                        Text("\(minutes)m")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.92))
                            .frame(maxWidth: .infinity)
                            .frame(height: 32)
                            .background(
                                model.durationSeconds == TimeInterval(minutes * 60)
                                    ? Color.white.opacity(0.17)
                                    : Color.white.opacity(0.045),
                                in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .stroke(Color.white.opacity(0.09), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 10)

            HStack(spacing: 7) {
                TextField("Custom minutes", text: $model.customMinutes)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 7))
                    .overlay {
                        RoundedRectangle(cornerRadius: 7)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    }
                    .onSubmit(applyCustomDuration)
                Button("Set", action: applyCustomDuration)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.88))
                    .padding(.horizontal, 13)
                    .frame(height: 30)
                    .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 7))
                    .buttonStyle(.plain)
                Text("1–1080 min")
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.38))
            }
            .padding(.bottom, 14)

            HStack(spacing: 12) {
                ForEach(TimerModel.palette) { color in
                    Button {
                        model.selectedColorName = color.name
                    } label: {
                        Circle()
                            .fill(color.swiftUIColor)
                            .frame(width: 23, height: 23)
                            .padding(3)
                            .overlay {
                                Circle().stroke(
                                    model.selectedColorName == color.name ? Color.white : Color.clear,
                                    lineWidth: 1.5
                                )
                            }
                    }
                    .buttonStyle(.plain)
                    .help(color.name)
                }
                Spacer()
            }
            .padding(.bottom, 17)

            HStack(spacing: 8) {
                Button(action: model.toggleRunning) {
                    Label(model.isRunning ? "Pause" : (model.remainingSeconds < model.durationSeconds ? "Resume" : "Start"),
                          systemImage: model.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.black.opacity(0.88))
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color(nsColor: model.selectedColor), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)

                Button(action: model.reset) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.78))
                        .frame(width: 42, height: 46)
                        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .help("Reset timer")
            }
        }
    }

    private var scaleBar: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let values = model.scaleValues
            let total = CGFloat(max(values.first ?? 1, 1))
            let totalMinutes = max(values.first ?? 1, 1)
            let leftInset: CGFloat = 27
            let rightInset: CGFloat = 15
            let scaleWidth = max(1, width - leftInset - rightInset)

            VStack(spacing: 6) {
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.2))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(nsColor: model.selectedColor))
                        .frame(width: width * model.progress)

                    Canvas { context, size in
                        for elapsedMinute in 0...totalMinutes {
                            let fraction = CGFloat(elapsedMinute) / total
                            let x = leftInset + scaleWidth * fraction
                            let isMajor = elapsedMinute % model.scaleIntervalMinutes == 0 || elapsedMinute == totalMinutes
                            let tickHeight: CGFloat = isMajor ? 21 : 11
                            let tickWidth: CGFloat = isMajor ? 1.8 : 1.2
                            let rect = CGRect(x: x - tickWidth / 2, y: (size.height - tickHeight) / 2, width: tickWidth, height: tickHeight)
                            let isOnFill = fraction <= model.progress
                            let tickColor = isOnFill ? Color.black.opacity(isMajor ? 0.68 : 0.48) : Color.white.opacity(isMajor ? 0.92 : 0.65)
                            context.fill(Path(rect), with: .color(tickColor))
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 2))
                }
                .frame(height: 27)

                GeometryReader { labelGeometry in
                    ForEach(values, id: \.self) { value in
                        let fraction = CGFloat((values.first ?? 0) - value) / total
                        let x = leftInset + scaleWidth * fraction
                        Text("\(value)")
                            .font(.system(size: 12, weight: .semibold, design: .rounded).monospacedDigit())
                            .foregroundStyle(Color.white.opacity(0.92))
                            .frame(width: 30, height: 18, alignment: .center)
                            .position(x: x, y: labelGeometry.size.height / 2)
                    }
                }
                .frame(height: 18)
            }
        }
    }

    private var settingsContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("SETTINGS")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1.5)
                .foregroundStyle(Color.white.opacity(0.48))

            Toggle(isOn: $model.showsMenuBarScale) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Show time labels in menu bar")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Choose a label interval in 5-minute steps.")
                        .font(.system(size: 10, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.48))
                }
            }
            .toggleStyle(.switch)
            .tint(Color(nsColor: model.selectedColor))

            HStack {
                VStack(alignment: .leading, spacing: 4) {
            Text("Label interval")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Ticks still mark every minute.")
                        .font(.system(size: 10, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.48))
                }
                Spacer()
                Button {
                    model.scaleIntervalMinutes = max(5, model.scaleIntervalMinutes - 5)
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 25, height: 25)
                        .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
                .disabled(model.scaleIntervalMinutes <= 5)
                Text("\(model.scaleIntervalMinutes)m")
                    .font(.system(size: 12, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .frame(width: 36)
                Button {
                    model.scaleIntervalMinutes = min(60, model.scaleIntervalMinutes + 5)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .frame(width: 25, height: 25)
                        .background(Color.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
                .disabled(model.scaleIntervalMinutes >= 60)
            }

            Text("The menu bar always shows one-minute ticks. Turn labels on to show the selected label interval there.")
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(.top, 15)
    }

    private func applyCustomDuration() {
        guard let minutes = Int(model.customMinutes), (1...1080).contains(minutes) else { return }
        model.setCustomMinutes(minutes)
        model.customMinutes = ""
    }
}
