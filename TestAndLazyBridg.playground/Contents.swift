import Foundation

 // MARK: - Замер времени (Тест показывает очень маленький результат оптимизации, из-за среды запуска)

func measure(label: String, block: () -> Void) {
    let start = CFAbsoluteTimeGetCurrent()
    block()
    let end = CFAbsoluteTimeGetCurrent()
    print(String(format: "%@: %.4f сек.", label, end - start))
}

// MARK: - Защита от оптимизации

@inline(never)
func blackhole<T>(_ value: T) {
    withUnsafePointer(to: value) { _ in }
}

// MARK: - Параметры теста

let count = 1_000_000
let iterations = 100_000

let keys = (0..<count).map { "key_\($0)" }
let values = (0..<count).map { $0 }

// Ключи для поиска — генерируем один раз, чтобы мерить именно поиск
let keysToLookup = (0..<iterations).map { _ in "key_\(Int.random(in: 0..<count))" }

// MARK: - Словари

let nativeDict = Dictionary(uniqueKeysWithValues: zip(keys, values))

let nsDict = NSDictionary(
    objects: values.map { $0 as Any },
    forKeys: keys as [NSCopying]
)
let bridgedDict = nsDict as! [String: Int]

// MARK: - Запуск

print("Тест поиска (\(iterations) чтений, ключи подготовлены заранее)\n")

measure(label: "Native") {
    for key in keysToLookup {
        blackhole(nativeDict[key])
    }
}

measure(label: "Cocoa") {
    for key in keysToLookup {
        blackhole(bridgedDict[key])
    }
}

// MARK: Смотрим на словарь в разных мирах Obj-c/Swift - Тут можно скелетно посмотреть Lazy Bridg

//// 1. Создаем "тяжелый" словарь в мире Objective-C
//let nsDict = NSMutableDictionary()
//nsDict["key1"] = "value1"
//nsDict["key2"] = "value2"
//
//// 2. Бриджим его в Swift (Нулевая стоимость)
//// В этот момент swiftDict под капотом использует Cocoa Storage (_Variant)
//var swiftDict = nsDict as! [String: String]
//
//// Функция для печати адреса объекта в памяти
//func getAddress(_ obj: UnsafeRawPointer) -> String {
//    return String(format: "%p", Int(bitPattern: obj))
//}
//
//print("Адрес исходного NSDictionary: \(getAddress(Unmanaged.passUnretained(nsDict).toOpaque()))")
//
//// 3. Чтение данных (CoW НЕ срабатывает)
//// Мы все еще смотрим в память NSDictionary
//if let value = swiftDict["key1"] {
//    print("Прочитали значение: \(value)")
//}
//
//// 4. Момент истины: Мутация (CoW в деле)
//// Как только мы меняем словарь, Swift понимает:
//// "Я не могу менять чужую память NSDictionary, пора переезжать в Native"
//swiftDict["key3"] = "new_value"
//
//// Теперь swiftDict отвязался от nsDict и создал свою структуру с метаданными и SIMD
//print("NSDictionary остался прежним: \(nsDict.count) элементов")
//print("Swift Dictionary теперь нативный: \(swiftDict.count) элементов")
