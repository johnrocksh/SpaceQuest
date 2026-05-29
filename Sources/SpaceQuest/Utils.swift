// ═══════════════════════════════════════════════════════════
// Utils.swift — ПРИМЕРЫ КОНСТРУКЦИЙ SWIFT
// ═══════════════════════════════════════════════════════════
// Этот файл НЕ используется в игре напрямую.
// Он — шпаргалка с примерами синтаксиса.
// Раскомментируй любой блок и запусти, чтобы проверить.
//
// 📌 КОНСТРУКЦИИ SWIFT В ЭТОМ ФАЙЛЕ:
//   • Функции (параметры, return, default, variadic)
//   • Closures (замыкания, @escaping)
//   • Memory / ARC (weak, unowned)
//   • async / await (асинхронность)
//   • enum (с rawValue и associated values)
//   • switch (с диапазонами и where)
//   • Optionals (?, !, ??, if let, guard let)
//   • Error handling (do-catch, throws)
//   • Protocol (протокол) + extension
//   • Generics <T> (обобщённые типы)
//   • Extension для стандартных типов

import Foundation

// ═══════════════════════════════════════════════════════════
// 1. ФУНКЦИИ
// ═══════════════════════════════════════════════════════════

/// 📌 Базовая функция: параметры + возвращаемое значение
///   func имя(параметр: Тип) -> ВозвращаемыйТип { ... }
func add(a: Int, b: Int) -> Int {
    return a + b
}
// Использование: add(a: 5, b: 3) → 8

/// 📌 Внешние и внутренние имена параметров
///   "to" — внешнее имя (для вызова),
///   "name" — внутреннее (внутри функции)
func greet(to name: String) {
    print("Привет, \(name)!")
}
// Вызов: greet(to: "Иван")

/// 📌 Параметр с значением по умолчанию
func multiply(_ a: Int, by b: Int = 2) -> Int {
    a * b  // 📌 return можно опустить, если одна строка
}
// multiply(5) → 10, multiply(5, by: 3) → 15

/// 📌 Variadic parameter (..., переменное число аргументов)
///   Внутри функции превращается в массив
func sum(_ numbers: Int...) -> Int {
    var total = 0
    for n in numbers {
        total += n
    }
    return total
}
// sum(1, 2, 3, 4, 5) → 15

/// 📌 inout — изменение параметра "по ссылке"
func increment(_ value: inout Int) {
    value += 1
}
// var x = 5; increment(&x) → x = 6

// ═══════════════════════════════════════════════════════════
// 2. CLOSURES (ЗАМЫКАНИЯ / КОЛБЭКИ)
// ═══════════════════════════════════════════════════════════

/// 📌 Closure — анонимная функция (лямбда, блок)
///   Можно передавать как значение и вызывать

// Тип: () -> Void (ничего не принимает, ничего не возвращает)
let sayHello: () -> Void = {
    print("👋 Привет от closure!")
}
// sayHello() → выведет "👋 Привет от closure!"

// Closure с параметрами: (Int, Int) -> Int
let addClosure: (Int, Int) -> Int = { a, b in
    return a + b
}
// addClosure(3, 4) → 7

// 📌 Shorthand argument names ($0, $1, $2...)
//   Для коротких closure можно не писать a, b in
let doubled: (Int) -> Int = { $0 * 2 }
// doubled(5) → 10

/// 📌 @escaping — closure, который "живёт" после возврата
///   из функции. Нужен для асинхронных операций
func runAfterDelay(seconds: Double, work: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
        work()  // work "захватила" контекст и выполнится позже
    }
    print("⏰ Таймер на \(seconds) сек запущен")
}
// runAfterDelay(seconds: 2) { print("2 сек прошло") }

/// 📌 Trailing closure — если closure последний параметр,
///   можно писать за скобками
// runAfterDelay(seconds: 1) {
//     print("Прошла 1 секунда")
// }

/// 📌 Capture list — захват переменных в closure
func makeCounter() -> () -> Int {
    var count = 0
    return {
        count += 1  // 📌 count захвачен из внешней функции
        return count
    }
}
// let counter = makeCounter()
// counter() → 1, counter() → 2, counter() → 3

// ═══════════════════════════════════════════════════════════
// 3. MEMORY / ARC
// ═══════════════════════════════════════════════════════════

/// ARC — Automatic Reference Counting.
/// Swift сам считает ссылки на объекты class.
/// Когда счётчик = 0, объект удаляется (deinit).

class Owner {
    let name: String
    var pet: Pet?  // сильная ссылка (strong)

    init(name: String) {
        self.name = name
        print("✅ Owner \(name) создан")
    }

    deinit { print("🗑️ Owner \(name) удалён") }
}

class Pet {
    let name: String

    // 📌 weak — СЛАБАЯ ссылка (не увеличивает счётчик ARC)
    //   weak может стать nil, когда объект удалён
    //   Используется, чтобы избежать retain cycle (цикла ссылок)
    weak var owner: Owner?

    init(name: String) {
        self.name = name
        print("✅ Pet \(name) создан")
    }

    deinit { print("🗑️ Pet \(name) удалён") }
}

// Пример: если обе ссылки сильные → цикл → утечка памяти
// weak на одной стороне разрывает цикл

// 📌 unowned — как weak, но НЕ Optional (не может быть nil)
//   ОПАСНО: если объект удалён, обращение к unowned — краш
//   Используется, когда гарантировано, что объект жив

// ═══════════════════════════════════════════════════════════
// 4. ASYNC / AWAIT
// ═══════════════════════════════════════════════════════════

// 📌 async — функция может приостанавливаться
// 📌 await — точка приостановки (ждём результат)
func loadUserData() async -> String {
    // 📌 Task.sleep — асинхронная задержка
    //   try? — игнорируем ошибку (если будет)
    try? await Task.sleep(nanoseconds: 1_000_000_000)  // 1 сек
    return "👤 Данные пользователя загружены"
}

// 📌 Task — запуск асинхронной задачи из синхронного контекста
func demoAsync() {
    Task {
        let result = await loadUserData()
        print(result)
    }
    print("⏳ Асинхронная задача запущена (не блокирует поток)")
}

// ═══════════════════════════════════════════════════════════
// 5. ENUM
// ═══════════════════════════════════════════════════════════

/// 📌 enum — перечисление (набор связанных значений)

// Простой enum
enum Direction {
    case north
    case south
    case east
    case west

    // 📌 Computed property внутри enum
    var emoji: String {
        switch self {
        case .north: return "⬆️"
        case .south: return "⬇️"
        case .east:  return "➡️"
        case .west:  return "⬅️"
        }
    }
}

// 📌 enum с rawValue (сырое значение)
enum Status: String {
    case success = "✅ Успех"
    case failure = "❌ Провал"
    case pending = "⏳ В процессе"

    var label: String { rawValue }
}
// Status.success.rawValue → "✅ Успех"

// 📌 enum с associated values (связанные значения)
enum RequestResult {
    case success(data: String)
    case failure(error: Error, code: Int)
    case loading(progress: Double)
}

// ═══════════════════════════════════════════════════════════
// 6. SWITCH
// ═══════════════════════════════════════════════════════════

func describeNumber(_ n: Int) -> String {
    // switch в Swift ОБЯЗАН быть исчерпывающим (exhaustive)
    // или содержать default
    switch n {
    case 0:
        return "ноль"
    case 1..<10:
        return "маленькое (1-9)"
    case 10..<100:
        return "среднее (10-99)"
    case let x where x.isMultiple(of: 2):
        return "чётное и большое"
    default:
        return "другое"
    }
}

// ═══════════════════════════════════════════════════════════
// 7. OPTIONALS
// ═══════════════════════════════════════════════════════════

// 📌 Optional — обёртка: значение ИЛИ nil
//   Объявляется: String? (сокращение от Optional<String>)

func demoOptionals(name: String?) {
    // 📌 if let — безопасное извлечение (binding)
    if let unwrapped = name {
        print("Имя: \(unwrapped) (длина: \(unwrapped.count))")
    } else {
        print("Имя не задано (nil)")
    }

    // 📌 guard let — ранний выход
    guard let name = name else {
        print("nil, выходим")
        return
    }
    print("Продолжаем с именем: \(name)")

    // 📌 ?? — nil-coalescing оператор (значение по умолчанию)
    // Здесь name уже не Optional (guard let), поэтому ?? не нужен
    print("Отображаемое имя: \(name)")

    // 📌 ! — force unwrap (ОПАСНО: краш при nil)
    // Только когда 100% уверены, что не nil
    // print(name!)  // краш, если name = nil
}

// ═══════════════════════════════════════════════════════════
// 8. ERROR HANDLING
// ═══════════════════════════════════════════════════════════

// 📌 Error — протокол для ошибок
enum AppError: Error {
    case notFound
    case badInput(message: String)
    case networkFailure(code: Int)
}

// 📌 throws — функция может выбросить ошибку
func loadConfig(path: String) throws -> String {
    guard !path.isEmpty else {
        throw AppError.badInput(message: "Путь пустой")
    }
    guard path.contains(".") else {
        throw AppError.notFound
    }
    return "config data"
}

// 📌 do-catch — обработка ошибок
func demoErrorHandling() {
    do {
        let data = try loadConfig(path: "config.json")
        print("Загружено: \(data)")
    } catch AppError.notFound {
        print("❌ Файл не найден")
    } catch AppError.badInput(let msg) {
        print("❌ Плохой ввод: \(msg)")
    } catch {
        print("❌ Другая ошибка: \(error)")
    }

    // 📌 try? — результат Optional (nil при ошибке)
    let _ = try? loadConfig(path: "")  // _ игнорируем результат

    // 📌 try! — принудительно (краш при ошибке)
    // let sure = try! loadConfig(path: "config.json")
}

// ═══════════════════════════════════════════════════════════
// 9. PROTOCOL + EXTENSION
// ═══════════════════════════════════════════════════════════

// 📌 Protocol — "контракт": какие свойства/методы должен иметь тип
protocol Describable {
    var description: String { get }
    func describe()
}

// 📌 Тип может подписать несколько протоколов через запятую
struct Item: Describable {
    let name: String
    let price: Double

    var description: String { "\(name): \(price)$" }

    func describe() {
        print("📦 \(description)")
    }
}

// 📌 Extension — добавляет функциональность существующему типу
//   Можно добавить методы, computed properties, протоколы
extension Int {
    var doubled: Int { self * 2 }
    var squared: Int { self * self }
    func isEven() -> Bool { self % 2 == 0 }
}
// 5.doubled → 10,  3.squared → 9,  4.isEven() → true

// ═══════════════════════════════════════════════════════════
// 10. GENERICS (ОБОБЩЁННЫЕ ТИПЫ)
// ═══════════════════════════════════════════════════════════

// 📌 <T> — обобщённый тип (Generic)
//   Функция работает с ЛЮБЫМ типом T

func swapValues<T>(_ a: inout T, _ b: inout T) {
    let temp = a
    a = b
    b = temp
}
// var x = 5, y = 10; swapValues(&x, &y) → x=10, y=5
// var a = "A", b = "B"; swapValues(&a, &b) → a="B", b="A"

// 📌 Generic с ограничением (where)
func findIndex<T: Equatable>(of value: T, in array: [T]) -> Int? {
    // T: Equatable — T должен поддерживать ==
    for (index, item) in array.enumerated() {
        if item == value {
            return index
        }
    }
    return nil
}
// findIndex(of: 3, in: [1, 2, 3, 4]) → Optional(2)

// ═══════════════════════════════════════════════════════════
// ИТОГ: ЧТО МЫ ВЫУЧИЛИ
// ═══════════════════════════════════════════════════════════
// ✅ var / let — изменяемые и неизменяемые переменные
// ✅ Типы: String, Int, Bool, Double, Array, Dictionary
// ✅ Optionals: ?, !, ??, if let, guard let
// ✅ Функции: параметры, return, default, variadic, inout
// ✅ Closures: { }, @escaping, trailing, capture list
// ✅ struct vs class (value vs reference, стек vs хип)
// ✅ enum: rawValue, associated values
// ✅ switch: диапазоны, where, исчерпываемость
// ✅ ARC: weak, unowned (память)
// ✅ async/await: Task, асинхронность
// ✅ Error handling: throws, do-catch, try?, try!
// ✅ Protocol + extension
// ✅ Generics <T>: обобщённое программирование
// ✅ Property observers: didSet, willSet
// ✅ Computed properties
// ✅ Lazy properties
// ✅ Наследование и override
// ✅ deinit
