import Foundation
import Testing
@testable import ScoreKit

/// Joue une suite d'échanges : "m" pour moi, "a" pour l'adversaire.
@discardableResult
private func play(_ rallies: String, in match: inout Match) -> [MatchEvent] {
    rallies.flatMap { match.addPoint($0 == "m" ? .me : .opponent) }
}

private func repeated(_ side: Character, _ count: Int) -> String {
    String(repeating: side, count: count)
}

@Suite("Règles d'un set")
struct SetRulesTests {
    @Test func setSeGagneA15() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 14), in: &match)
        #expect(match.phase == .playing)
        let events = match.addPoint(.me)
        #expect(events.contains(.setWon(.me)))
        #expect(match.phase == .setOver(winner: .me))
        #expect(match.setsWon(.me) == 1)
    }

    @Test func deuxPointsDEcartA14Partout() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 14) + repeated("a", 14), in: &match)
        play("m", in: &match)
        #expect(match.phase == .playing)
        play("m", in: &match)
        #expect(match.phase == .setOver(winner: .me))
        #expect(match.score(.me) == 16)
    }

    @Test func plafondA21() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 14) + repeated("a", 14), in: &match)
        for _ in 0..<6 { play("ma", in: &match) }
        #expect(match.score(.me) == 20)
        #expect(match.score(.opponent) == 20)
        #expect(match.phase == .playing)
        play("a", in: &match)
        #expect(match.phase == .setOver(winner: .opponent))
        #expect(match.score(.opponent) == 21)
    }

    @Test func ancienFormat21Plafond30() {
        var match = Match(rules: .twentyOne, firstServer: .me)
        play(repeated("m", 20) + repeated("a", 20), in: &match)
        for _ in 0..<9 { play("ma", in: &match) }
        #expect(match.score(.me) == 29)
        #expect(match.phase == .playing)
        play("m", in: &match)
        #expect(match.phase == .setOver(winner: .me))
        #expect(match.score(.me) == 30)
    }

    @Test func pauseUneSeuleFoisA8() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 7), in: &match)
        let result1 = match.addPoint(.me)
        #expect(result1.contains(.interval))
        let after = play(repeated("a", 8), in: &match)
        #expect(!after.contains(.interval))
    }

    @Test func pauseA11EnFormat21() {
        var match = Match(rules: .twentyOne, firstServer: .me)
        let result2 = play(repeated("a", 10), in: &match)
        #expect(!result2.contains(.interval))
        let result3 = match.addPoint(.opponent)
        #expect(result3.contains(.interval))
    }

    @Test func pasDePointApresLaFinDuSet() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 15), in: &match)
        let result4 = match.addPoint(.opponent)
        #expect(result4.isEmpty)
        #expect(match.score(.opponent) == 0)
    }

    @Test func balleDeSetSignalee() {
        var match = Match(rules: .fifteen, firstServer: .me)
        let result5 = play(repeated("m", 14), in: &match)
        #expect(result5.last == .setPoint(.me))
    }
}

@Suite("Service")
struct ServeTests {
    @Test func leGagnantDeLEchangeSert() {
        var match = Match(rules: .fifteen, firstServer: .opponent)
        #expect(match.server == .opponent)
        #expect(match.serviceCourt == .right)
        play("m", in: &match)
        #expect(match.server == .me)
        #expect(match.serviceCourt == .left)
        play("m", in: &match)
        #expect(match.serviceCourt == .right)
    }

    @Test func leGagnantDuSetSertAuSuivant() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("a", 15), in: &match)
        let result6 = match.startNextSet()
        #expect(result6)
        #expect(match.server == .opponent)
        #expect(match.score(.opponent) == 0)
    }

    @Test func appuiLongDonneLeServiceSansToucherLeScore() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play("mma", in: &match)
        match.giveServe(to: .me)
        #expect(match.server == .me)
        #expect(match.score(.me) == 2)
        #expect(match.score(.opponent) == 1)
        play("a", in: &match)
        #expect(match.server == .opponent)
    }
}

@Suite("Correction par -1")
struct MinusOneTests {
    @Test func moinsUnAZeroNeFaitRien() {
        var match = Match(rules: .fifteen, firstServer: .me)
        let result7 = match.removePoint(.me)
        #expect(!result7)
        #expect(match.score(.me) == 0)
    }

    @Test func erreurVieilleDeQuatreEchanges() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play("mmama", in: &match)
        let result8 = match.removePoint(.me)
        #expect(result8)
        #expect(match.score(.me) == 2)
        #expect(match.score(.opponent) == 2)
        #expect(match.server == .opponent)
    }

    @Test func moinsUnSurLeDernierPointRendLeService() {
        var match = Match(rules: .fifteen, firstServer: .opponent)
        play("am", in: &match)
        match.removePoint(.me)
        #expect(match.server == .opponent)
        match.removePoint(.opponent)
        #expect(match.server == .opponent)
    }

    @Test func moinsUnRouvreLeSet() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("a", 9) + repeated("m", 15), in: &match)
        #expect(match.phase == .setOver(winner: .me))
        let result9 = match.removePoint(.me)
        #expect(result9)
        #expect(match.phase == .playing)
        #expect(match.setsWon(.me) == 0)
        #expect(match.score(.me) == 14)
        #expect(match.score(.opponent) == 9)
    }

    @Test func moinsUnRouvreLeMatch() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 15), in: &match)
        match.startNextSet()
        let result10 = play(repeated("m", 15), in: &match)
        #expect(result10.contains(.matchWon(.me)))
        #expect(match.phase == .matchOver(winner: .me))
        match.removePoint(.me)
        #expect(match.phase == .playing)
        #expect(match.setsWon(.me) == 1)
    }

    @Test func retirerUnPointAuPerdantNeRouvrePasUnSetGagne() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("a", 9) + repeated("m", 15), in: &match)
        let result11 = match.removePoint(.opponent)
        #expect(result11)
        #expect(match.phase == .setOver(winner: .me))
        #expect(match.finishedSets == [SetScore(me: 15, opponent: 8)])
    }

    /// 16-14 : enlever un point à l'adversaire donne 16-13, impossible en
    /// vrai, mais le set reste gagné et le joueur peut encore corriger.
    @Test func correctionApresProlongationResteCoherente() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 14) + repeated("a", 14) + "mm", in: &match)
        match.removePoint(.opponent)
        #expect(match.phase == .setOver(winner: .me))
        match.removePoint(.me)
        #expect(match.phase == .setOver(winner: .me))
        match.removePoint(.me)
        #expect(match.phase == .playing)
    }

    @Test func moinsUnEnDebutDeSetNeToucheePasLeSetPrecedent() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 15), in: &match)
        match.startNextSet()
        let result12 = match.removePoint(.me)
        #expect(!result12)
        #expect(match.setsWon(.me) == 1)
        #expect(match.server == .me)
    }

    @Test func laPauseNeSeRepetePasApresCorrection() {
        var match = Match(rules: .fifteen, firstServer: .me)
        play(repeated("m", 8), in: &match)
        match.removePoint(.me)
        let result13 = match.addPoint(.me)
        #expect(!result13.contains(.interval))
    }
}

@Suite("Match complet")
struct FullMatchTests {
    @Test func troisSetsAvecChangementDeCoteA8() {
        var match = Match(rules: .fifteen, firstServer: .me)
        let result14 = match.startNextSet()
        #expect(!result14)
        play(repeated("m", 15), in: &match)
        let result15 = match.startNextSet()
        #expect(result15)
        play(repeated("a", 15), in: &match)
        #expect(match.phase == .setOver(winner: .opponent))
        let result16 = match.startNextSet()
        #expect(result16)
        let atEight = play(repeated("a", 8), in: &match)
        #expect(atEight.contains(.changeEnds))
        play(repeated("m", 15), in: &match)
        #expect(match.phase == .matchOver(winner: .me))
        #expect(match.finishedSets.count == 3)
        let result17 = match.startNextSet()
        #expect(!result17)
    }

    @Test func pasDeChangementDeCoteAuPremierSet() {
        var match = Match(rules: .fifteen, firstServer: .me)
        let result18 = play(repeated("m", 8), in: &match)
        #expect(!result18.contains(.changeEnds))
    }

    @Test func unMatchSauvegardeReprendALIdentique() throws {
        var match = Match(rules: .fifteen, firstServer: .opponent)
        play(repeated("m", 15), in: &match)
        match.startNextSet()
        play("maam", in: &match)
        match.giveServe(to: .opponent)
        let data = try JSONEncoder().encode(match)
        #expect(try JSONDecoder().decode(Match.self, from: data) == match)
    }
}
