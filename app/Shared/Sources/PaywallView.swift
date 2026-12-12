#if os(iOS) && !APP_EXTENSION
import StoreKit
import SwiftUI

/// §4/§18's paywall. Everything App Review checks is on this one screen,
/// readable without buying anything: subscription length, price per period,
/// what's included, Restore Purchases, and links to the Terms and Privacy
/// Policy. And everything §4 says about selling to minors: no countdowns, no
/// urgency, the price stated plainly — every price is StoreKit's own, in the
/// athlete's currency — and a line that a parent may need to approve, with
/// Ask to Buy's waiting state shown as a real state, not a failure. The
/// introductory offer (new subscribers) is shown next to the regular price it
/// renews at, never on its own.
public struct PaywallView: View {
    let athlete: Athlete
    /// Which feature brought the athlete here, shown first in the list.
    let highlight: ProFeature?

    @Environment(\.dismiss) private var dismiss
    @State private var store = ProStore.shared
    @State private var selectedID = ProStore.yearlyID
    /// Products whose introductory offer this Apple ID can still use.
    @State private var introEligible: Set<String> = []
    @State private var pickedByHand = false

    public init(athlete: Athlete, highlight: ProFeature? = nil) {
        self.athlete = athlete
        self.highlight = highlight
    }

    private var features: [ProFeature] {
        // Only what really is Pro in the app — each has a gate.
        let all: [ProFeature] = [
            .myWorkouts, .shareWorkouts, .unlimitedLessons, .skillBlocks,
            .multipleSports, .fullSeasonCalendar, .detailedTracking, .exerciseProgress, .fullHistory,
            .videoJumpTest, .visualization, .moreCalendars, .coachWorkouts, .coachNotes, .dataExport,
        ]
        guard let highlight, all.contains(highlight) else { return all }
        return [highlight] + all.filter { $0 != highlight }
    }

    private var selectedProduct: Product? {
        store.products.first { $0.id == selectedID }
    }

    public var body: some View {
        VStack(spacing: 0) {
            // The same bar as every popup; Restore Purchases sits once, in the footer with the terms.
            SheetTopBar(onLeading: { dismiss() })

            ScrollView {
                VStack(alignment: .leading, spacing: Space.xl) {
                    header
                    // Prices first: what it costs is never below the fold.
                    planCards
                    statusBanner
                    featureList
                    freeForeverNote
                }
                .padding(.horizontal, Layout.page)
                .padding(.top, Layout.titleTop)
                .padding(.bottom, Space.xl)
            }
            .scrollIndicators(.hidden)

            footer
        }
        .appScreen()
        .pageSizedSheet()
        .task {
            // Fresh every time: a price or offer changed in App Store Connect
            // shows here without restarting the app.
            await store.loadProducts()
            await checkOffers()
        }
        .onChange(of: store.products.count) {
            Task { await checkOffers() }
        }
        .onChange(of: store.isPro) {
            if store.isPro { dismiss() }
        }
    }

    /// Which offers apply; with an offer on monthly, that plan starts selected.
    private func checkOffers() async {
        var eligible: Set<String> = []
        for product in store.products {
            if product.subscription?.introductoryOffer != nil, await product.subscription?.isEligibleForIntroOffer == true {
                eligible.insert(product.id)
            }
        }
        introEligible = eligible
        if !pickedByHand, eligible.contains(ProStore.monthlyID) { selectedID = ProStore.monthlyID }
    }

    private func offer(for product: Product) -> Product.SubscriptionOffer? {
        guard introEligible.contains(product.id) else { return nil }
        return product.subscription?.introductoryOffer
    }

    // MARK: - Sections

    private var header: some View {
        // V8: one big sentence carries the offer; prices right under it.
        // V9: it sits on the screen's one aura card (training lemon), the colour with a job.
        AuraCard(.training, focus: .topTrailing) {
            Headline([.strong("Train smarter with Pro."),
                      .soft(" Everything free, plus a plan that's fully yours and unlimited learning.")], size: 32)
        }
    }

    private var featureList: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            ForEach(features, id: \.self) { feature in
                // The tick sits on the first line, also when the line wraps.
                HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                    // V9: a thin ink tick — the charcoal stays for the one action below.
                    Image(systemName: "checkmark")
                        .font(.footnote.weight(.regular))
                        .foregroundStyle(AppTheme.ink)
                        .frame(width: 16, alignment: .leading)
                        .accessibilityHidden(true)
                    Text(feature.proDescription)
                        .font(.subheadline.weight(feature == highlight ? .semibold : .regular))
                        .foregroundStyle(AppTheme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
        }
        .cardStyle()
    }

    private var freeForeverNote: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s) {
            Image(systemName: "heart")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 16, alignment: .leading)
                .accessibilityHidden(true)
            Text("Always free: check-in, your plan, every workout, logging, Watch, short lessons daily, the Academy, teams.")
                .font(.footnote)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        // Lined up with the feature list's text above it.
        .padding(.horizontal, Layout.card)
    }

    @ViewBuilder
    private var planCards: some View {
        if store.isLoadingProducts && store.products.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: 120)
        } else if store.products.isEmpty && DemoData.isEnabled {
            // Screenshot runs have no StoreKit: show the real App Store prices.
            VStack(spacing: Space.s) {
                demoPlan("Yearly", "$24.99 per year · $2.08/month", badge: "Save 30%", selected: false)
                demoPlan("Monthly", "$0.99/month for your first 3 months, then $2.99/month", badge: "−67%", selected: true)
            }
        } else if store.products.isEmpty {
            VStack(spacing: Space.s) {
                Text("Prices aren't available right now. Check your connection, then try again.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                Button("Try again") { Task { await store.loadProducts() } }
                    .buttonStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .cardStyle()
        } else {
            VStack(spacing: Space.s) {
                ForEach(store.products, id: \.id) { product in
                    planCard(product)
                }
            }
        }
    }

    private func demoPlan(_ title: String, _ price: String, badge: String?, selected: Bool) -> some View {
        // V9: the same glass choice as the real plan cards — brighter plate, ink edge, check puck.
        HStack(spacing: Space.m) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                    Text(title).scaledFont(size: 17, weight: .medium, relativeTo: .body).foregroundStyle(AppTheme.ink)
                    if let badge {
                        Text(badge)
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                Text(price).font(.subheadline).foregroundStyle(AppTheme.secondaryText)
            }
            Spacer(minLength: 0)
            CheckPuck(on: selected, size: 26)
        }
        .padding(Layout.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .selectableSurface(selected, shape: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
    }

    private func planCard(_ product: Product) -> some View {
        let isSelected = product.id == selectedID
        let isYearly = product.id == ProStore.yearlyID
        return Button {
            selectedID = product.id
            pickedByHand = true
        } label: {
            HStack(spacing: Space.m) {
                VStack(alignment: .leading, spacing: Space.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                        Text(isYearly ? "Yearly" : "Monthly")
                            .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                            .foregroundStyle(AppTheme.ink)
                        // Unslop (2026-12-01): the saving is quiet text, not a coloured badge.
                        if let offer = offer(for: product), let reduced = reductionText(offer, regular: product) {
                            Text(reduced)
                                .font(.footnote.monospacedDigit())
                                .foregroundStyle(AppTheme.secondaryText)
                        } else if isYearly, let saving = savingText {
                            Text(saving)
                                .font(.footnote.monospacedDigit())
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                    if let offer = offer(for: product) {
                        // The regular price, struck through, next to the offer — and what it renews at.
                        if offer.paymentMode == .freeTrial {
                            let total = offer.periodCount * offer.period.value
                            Text(tr("Free for \(total) \(unitWord(offer.period.unit, count: total))"))
                                .scaledFont(size: 24, weight: .light, relativeTo: .title2)
                                .foregroundStyle(AppTheme.ink)
                        } else {
                            // Old price, offer and unit on one baseline.
                            HStack(alignment: .firstTextBaseline, spacing: Space.xs) {
                                Text(product.displayPrice)
                                    .strikethrough()
                                    .foregroundStyle(AppTheme.secondaryText)
                                // V9: the price is the message — big and light.
                                Text(offer.displayPrice)
                                    .scaledFont(size: 28, weight: .light, relativeTo: .title2, monospacedDigit: true)
                                    .foregroundStyle(AppTheme.ink)
                                Text("/ \(unitWord(offer.period.unit, count: 1))")
                                    .foregroundStyle(AppTheme.ink)
                            }
                            .font(.subheadline)
                        }
                        // What it renews at, as readable as the offer itself.
                        Text(offer.paymentMode == .freeTrial
                             ? tr("Then \(product.displayPrice) per \(product.subscription.map { unitWord($0.subscriptionPeriod.unit, count: 1) } ?? "month")")
                             : offerTerms(offer, regular: product))
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(isYearly
                             ? tr("\(product.displayPrice) per year\(product.monthlyEquivalent.map { " · \($0)/month" } ?? "")")
                             : tr("\(product.displayPrice) per month"))
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                Spacer(minLength: 0)
                CheckPuck(on: isSelected, size: 26)
            }
            .padding(Layout.card)
            .frame(maxWidth: .infinity, alignment: .leading)
            // V9: glass choice; the picked plan gets the brighter plate and an ink edge.
            .selectableSurface(isSelected, shape: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(offer(for: product).map { "\(isYearly ? "Yearly" : "Monthly"), \(offerTerms($0, regular: product))" }
                            ?? (isYearly ? tr("Yearly, \(product.displayPrice) per year") : tr("Monthly, \(product.displayPrice) per month")))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// "€0.99/month for your first 3 months, then €2.99/month."
    private func offerTerms(_ offer: Product.SubscriptionOffer, regular: Product) -> String {
        let total = offer.periodCount * offer.period.value
        let span = "\(total) \(unitWord(offer.period.unit, count: total))"
        let renewal = "\(regular.displayPrice)/\(regular.subscription.map { unitWord($0.subscriptionPeriod.unit, count: 1) } ?? "month")"
        switch offer.paymentMode {
        case .freeTrial: return tr("Free for your first \(span), then \(renewal)")
        case .payUpFront: return tr("\(offer.displayPrice) for your first \(span), then \(renewal)")
        default: return tr("\(offer.displayPrice)/\(unitWord(offer.period.unit, count: 1)) for your first \(span), then \(renewal)")
        }
    }

    /// "−67%": how much lower the offer is than the regular price per period.
    private func reductionText(_ offer: Product.SubscriptionOffer, regular: Product) -> String? {
        // A free trial already says "Free for 7 days" in the row: no second badge.
        if offer.paymentMode == .freeTrial { return nil }
        guard offer.paymentMode == .payAsYouGo, regular.price > 0,
              offer.period.unit == regular.subscription?.subscriptionPeriod.unit else { return nil }
        let percent = NSDecimalNumber(decimal: (1 - offer.price / regular.price) * 100).intValue
        return percent > 0 ? "−\(percent)%" : nil
    }

    private func unitWord(_ unit: Product.SubscriptionPeriod.Unit, count: Int) -> String {
        let word: String
        switch unit {
        case .day: word = "day"
        case .week: word = "week"
        case .month: word = "month"
        case .year: word = "year"
        @unknown default: word = "period"
        }
        return count == 1 ? word : word + "s"
    }

    /// "Save 44%" versus twelve months of the monthly plan.
    private var savingText: String? {
        guard let yearly = store.yearly, let monthly = store.monthly, monthly.price > 0 else { return nil }
        let twelveMonths = monthly.price * 12
        let saving = (twelveMonths - yearly.price) / twelveMonths * 100
        let percent = NSDecimalNumber(decimal: saving).intValue
        return percent > 0 ? tr("Save \(percent)%") : nil
    }

    @ViewBuilder
    private var statusBanner: some View {
        switch store.purchaseState {
        case .pending:
            HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                Image(systemName: "hourglass")
                    .font(.body.weight(.light))
                    .foregroundStyle(AppTheme.amber)
                    .frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Space.xxs) {
                    Text("Waiting for approval")
                        .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                        .foregroundStyle(AppTheme.ink)
                    Text("A parent needs to approve this. Pro unlocks as soon as they do.")
                        .font(.footnote)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .cardStyle()
        case .failed(let message):
            Text(message)
                .font(.footnote)
                .foregroundStyle(AppTheme.danger)
                .frame(maxWidth: .infinity, alignment: .leading)
        case .purchased:
            Label("You're Pro. Thanks for supporting ATHLE.", systemImage: "checkmark.seal")
                .font(.body.weight(.medium))
                .foregroundStyle(AppTheme.green)
        case .idle, .purchasing:
            EmptyView()
        }
    }

    /// The selected plan's offer terms, stated in full above the button.
    private var footerTerms: String {
        guard let product = selectedProduct, let offer = offer(for: product) else { return "" }
        return offerTerms(offer, regular: product) + ". "
    }

    private var footer: some View {
        VStack(spacing: Space.s) {
            Button {
                guard let product = selectedProduct else { return }
                Task { await store.purchase(product, athleteId: athlete.id) }
            } label: {
                if store.purchaseState == .purchasing {
                    ProgressView().tint(AppTheme.onAccent)
                } else {
                    Text(store.purchaseState == .pending ? "Waiting for approval"
                         : (selectedProduct.flatMap { offer(for: $0) }.map { tr("Start for \($0.displayPrice)") } ?? "Continue"))
                }
            }
            .buttonStyle(.primary)
            .disabled(selectedProduct == nil || store.purchaseState == .purchasing || store.purchaseState == .pending)

            Text(footerTerms + "Renews automatically until cancelled. Cancel anytime in Settings → Apple ID → Subscriptions. A parent may need to approve the purchase.")
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: Space.l) {
                Link("Terms of Use", destination: AppConfig.backendBaseURL.appending(path: "terms"))
                Link("Privacy Policy", destination: AppConfig.backendBaseURL.appending(path: "privacy"))
                Button("Restore Purchases") { Task { await store.restore() } }
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(AppTheme.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .frame(minHeight: 44)
        }
        .padding(.horizontal, Layout.page)
        .padding(.top, Space.s)
        .padding(.bottom, Space.xxs)
        .background(AppTheme.background)
        .overlay(alignment: .top) {
            LinearGradient(colors: [AppTheme.background.opacity(0), AppTheme.background], startPoint: .top, endPoint: .bottom)
                .frame(height: Space.l)
                .offset(y: -Space.l)
                .allowsHitTesting(false)
        }
    }
}

/// Me tab row: shows Pro status, opens the paywall or Apple's manage screen,
/// and §18's non-blocking billing-retry banner.
public struct SubscriptionRow: View {
    let athlete: Athlete
    @State private var store = ProStore.shared
    @State private var showingPaywall = false
    @State private var showingManage = false
    @State private var redeeming = false

    public init(athlete: Athlete) {
        self.athlete = athlete
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Button {
                if store.isPro { showingManage = true } else { showingPaywall = true }
            } label: {
                // The same row as Me's list cards: 28 pt glyph column, title 17 medium, a line under it.
                HStack(spacing: Space.s) {
                    Image(systemName: "crown")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(store.isPro ? AppTheme.amber : AppTheme.secondaryText)
                        .frame(width: 28)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Space.xxs) {
                        Text(store.isPro ? "ATHLE Pro" : "Upgrade to Pro")
                            .scaledFont(size: 17, weight: .medium, relativeTo: .body)
                            .foregroundStyle(AppTheme.ink)
                        Text(statusLine)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: Space.xs)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(.vertical, Space.xs)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.pressable)

            if store.isInBillingRetry {
                Label("Payment problem: Pro stays on while Apple retries. Update it in Settings.", systemImage: "exclamationmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.amber)
                    .padding(.leading, 28 + Space.s)
            }
            if store.purchaseState == .pending {
                Label("Waiting for a parent to approve your purchase.", systemImage: "hourglass")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.leading, 28 + Space.s)
            }
            if !store.isPro {
                // Team plans: a club or school gets codes for its players.
                Button("Redeem a code") { redeeming = true }
                    .buttonStyle(.quiet)
                    // Starts on the row's text edge (glyph column 28 + 12).
                    .padding(.leading, 28 + Space.s)
                    .padding(.bottom, Space.xs)
            }
        }
        .paywallSheet(isPresented: $showingPaywall, athlete: athlete)
        .manageSubscriptionsSheet(isPresented: $showingManage)
        .offerCodeRedemption(isPresented: $redeeming) { _ in
            Task { await store.refreshEntitlements() }
        }
    }

    private var statusLine: String {
        if store.isPro {
            if let until = store.serverProUntil {
                return tr("Active until \(until.formatted(date: .abbreviated, time: .omitted))")
            }
            return "Active"
        }
        return "Unlimited skill plans, several sports, every progress chart"
    }
}

extension View {
    /// On iPad a plain sheet is a small form sheet that squeezes the plans
    /// and the feature list; page size shows the whole paywall. iPhone
    /// sheets are unchanged.
    @ViewBuilder
    func pageSizedSheet() -> some View {
        if #available(iOS 18.0, *) {
            presentationSizing(.page)
        } else {
            self
        }
    }
}

public extension View {
    /// Presents the paywall as a sheet — only ever in response to the
    /// athlete tapping something gated, never on its own.
    func paywallSheet(isPresented: Binding<Bool>, athlete: Athlete, highlight: ProFeature? = nil) -> some View {
        sheet(isPresented: isPresented) {
            PaywallView(athlete: athlete, highlight: highlight)
        }
    }
}
#endif
