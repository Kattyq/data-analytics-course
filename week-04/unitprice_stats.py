import math
import sqlite3
import statistics


def load_prices():
    # только продажи (Quantity > 0) и цена больше 0: нули и минусы это не цены товаров
    conn = sqlite3.connect("data/retail.db")
    rows = conn.execute(
        "SELECT UnitPrice FROM retail WHERE Quantity > 0 AND UnitPrice > 0"
    ).fetchall()
    conn.close()
    return [row[0] for row in rows]


def mean_std(values):
    n = len(values)
    mean = sum(values) / n
    # Для каждого числа v:
    #   отклонение (deviation) = v - среднее: насколько число далеко от среднего и сразу возводим в квадрат (** 2), чтобы минусы не съели плюсы
    # Пример: отклонения -2, 0, 0, 0, 2 -> квадраты [4, 0, 0, 0, 4]
    # Внутри скрыт цикл: for v in values
    squares = [(v - mean) ** 2 for v in values]
    # Дисперсия (variance) = сумма квадратов / (n - 1).
    # Делим на n - 1, а не на n: это выборочная дисперсия (sample variance),
    # Пример: (4 + 0 + 0 + 0 + 4) / (5 - 1) = 8 / 4 = 2
    variance = sum(squares) / (n - 1)
    # Стандартное отклонение (std) = квадратный корень из дисперсии.
    # Корень возвращает разброс в тех же единицах, что и данные (в фунтах, а не в "фунтах в квадрате").
    # Пример: корень из 2 = 1.414...
    std = math.sqrt(variance)
    return variance, mean, std


if __name__ == "__main__":
    prices = load_prices()
    var, m, s = mean_std(prices)
    print(f"цен: {len(prices)}")
    print(f"variance(дисперсия) = {var:.2f} mean = {m:.2f}, std(стандартное отклонение) = {s:.2f}")
    assert abs(m - statistics.mean(prices)) < 1e-6
    assert abs(s - statistics.stdev(prices)) < 1e-6
    print("Проверка пройдена")

    # ---- C4. Среднее против медианы ----

    med = statistics.median(prices)
    print(f"median = {med:.2f}")

    # самая большая цена: есть ли действительно огромные значения?
    print(f"max = {max(prices):.2f}")

    # сколько строк дороже 100 фунтов: это и есть «хвост» (tail)
    # внутри скрыт цикл: for p in prices, оставляем только p > 100
    expensive = [p for p in prices if p > 100]
    print(f"цен дороже 100: {len(expensive)} из {len(prices)}")

    # Вывод: типичный товар стоит около 2.08 фунта (медиана), а среднее 3.91 завышено
    # из-за небольшого числа очень дорогих строк (2 строки дороже 10000 фунтов,
    # в основном служебные: доставка POSTAGE, ручные правки Manual).
    # Для отчёта о «типичной цене» берём медиану, а не среднее.

