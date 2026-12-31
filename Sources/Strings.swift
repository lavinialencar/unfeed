// Which language the app speaks. The texts are in Strings-<language>.swift, one file for each; the key is
// the Portuguese text, written in the code itself.
// To add a language: copy Strings-en.swift, translate the right side, and add the new case below.
//
// Which language to use: what the user chose in App Settings (Language) or, in Automatic, the Mac's
// (System Settings > General > Language & Region). A Mac in a language that is not here shows English.
import Foundation

enum Idioma: String, CaseIterable {
  case en, de, es, fr, it, pt, ja, ko, zh, zhHant = "zh-Hant"
  var nome: String {
    switch self {
    case .en: return "English"
    case .de: return "Deutsch"
    case .es: return "Español"
    case .fr: return "Français"
    case .it: return "Italiano"
    case .pt: return "Português"
    case .ja: return "日本語"
    case .ko: return "한국어"
    case .zh: return "简体中文"
    case .zhHant: return "繁體中文"
    }
  }
  var textos: [String: String] {
    switch self {
    case .en: return TEXTOS_EN
    case .de: return TEXTOS_DE
    case .es: return TEXTOS_ES
    case .fr: return TEXTOS_FR
    case .it: return TEXTOS_IT
    case .pt: return TEXTOS_PT
    case .ja: return TEXTOS_JA
    case .ko: return TEXTOS_KO
    case .zh: return TEXTOS_ZH_HANS
    case .zhHant: return TEXTOS_ZH_HANT
    }
  }
}

// "auto" or one of the codes above, saved in settings
var escolhaDeIdioma: String { UserDefaults.standard.string(forKey: "idioma") ?? "auto" }

var idiomaAtual: Idioma {
  if let i = Idioma(rawValue: escolhaDeIdioma) { return i }
  let doMac = Locale.preferredLanguages.first?.lowercased() ?? "en"
  if doMac.hasPrefix("zh") { return chinesTradicional(doMac) ? .zhHant : .zh }
  return Idioma(rawValue: String(doMac.prefix { $0 != "-" && $0 != "_" })) ?? .en
}

// tr("Inscrições") returns the text in the current language; without translation, in English or, in the last case, the Portuguese itself
func tr(_ pt: String) -> String {
  let i = idiomaAtual
  return i == .pt ? pt : i.textos[pt] ?? TEXTOS_EN[pt] ?? pt
}
// Traditional script: zh-Hant, and Taiwan, Hong Kong and Macau without the script written
func chinesTradicional(_ codigo: String) -> Bool {
  let c = codigo.lowercased()
  return c.hasPrefix("zh") && !c.contains("hans") && ["hant", "-tw", "-hk", "-mo"].contains { c.contains($0) }
}

// texts that appear inside the page, delivered to page.js: the same table, with the key in Portuguese
func textosDaPagina() -> [String: String] {
  let i = idiomaAtual
  return i == .pt ? TEXTOS_PT : TEXTOS_EN.merging(i.textos) { _, n in n }
}

// Portuguese is the key, so only the texts with a short key need to be here
let TEXTOS_PT: [String: String] = [
  "aSeguir": "A seguir",
  "sair": "Sair do modo cinema (Esc)",
  "voltar": "Voltar 10 segundos (←)",
  "tocar": "Tocar ou pausar (espaço)",
  "avancar": "Avançar 10 segundos (→)",
]
