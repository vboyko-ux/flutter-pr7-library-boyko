import 'book.dart';

/// Тестовий каталог бібліотеки коледжу (18 книг, дані в пам'яті).
const List<Book> catalog = [
  Book(id: '1', title: 'Тіні забутих предків', author: 'Михайло Коцюбинський', year: 1911, genre: Genre.classic, pages: 128, copies: 4,
      description: 'Повість про кохання Івана й Марічки на тлі гуцульських звичаїв і карпатської природи.'),
  Book(id: '2', title: 'Кайдашева сім\'я', author: 'Іван Нечуй-Левицький', year: 1879, genre: Genre.classic, pages: 224, copies: 5,
      description: 'Сатирична повість про родинні сварки в селі Семигори — класика української прози.'),
  Book(id: '3', title: 'Intermezzo', author: 'Михайло Коцюбинський', year: 1908, genre: Genre.classic, pages: 48, copies: 2,
      description: 'Імпресіоністична новела про втомлену душу митця, що шукає спокою в природі.'),
  Book(id: '4', title: 'Лісова пісня', author: 'Леся Українка', year: 1911, genre: Genre.classic, pages: 160, copies: 3,
      description: 'Драма-феєрія про Мавку й Лукаша, про вірність мрії та ціну зради.'),
  Book(id: '5', title: 'Чорна рада', author: 'Пантелеймон Куліш', year: 1857, genre: Genre.classic, pages: 320, copies: 2,
      description: 'Перший український історичний роман — події Чорної ради 1663 року.'),
  Book(id: '6', title: 'Felix Austria', author: 'Софія Андрухович', year: 2014, genre: Genre.modern, pages: 288, copies: 2,
      description: 'Станиславів кінця XIX століття: історія служниці Стефи та її пані Аделі.'),
  Book(id: '7', title: 'Інтернат', author: 'Сергій Жадан', year: 2017, genre: Genre.modern, pages: 336, copies: 3,
      description: 'Три дні дороги вчителя через місто, охоплене війною, щоб забрати племінника.'),
  Book(id: '8', title: 'Солодка Даруся', author: 'Марія Матіос', year: 2004, genre: Genre.modern, pages: 208, copies: 2,
      description: 'Драма жінки з буковинського села, у долі якої відлунює історія XX століття.'),
  Book(id: '9', title: 'Ворошиловград', author: 'Сергій Жадан', year: 2010, genre: Genre.modern, pages: 448, copies: 1,
      description: 'Герман повертається в рідне містечко на сході й мусить вирішити, за що він готовий боротися.'),
  Book(id: '10', title: 'Чистий код', author: 'Роберт Мартін', year: 2008, genre: Genre.programming, pages: 464, copies: 6,
      description: 'Як писати код, який легко читати й змінювати: імена, функції, коментарі, тести.'),
  Book(id: '11', title: 'Flutter у дії', author: 'Ерік Віндмілл', year: 2020, genre: Genre.programming, pages: 368, copies: 4,
      description: 'Віджети, стан, навігація й анімації у Flutter на практичних прикладах.'),
  Book(id: '12', title: 'Алгоритми. Ілюстрований посібник', author: 'Адітья Бхаргава', year: 2016, genre: Genre.programming, pages: 256, copies: 5,
      description: 'Бінарний пошук, сортування, графи й динамічне програмування — з малюнками.'),
  Book(id: '13', title: 'Прагматичний програміст', author: 'Д. Томас, Е. Гант', year: 2019, genre: Genre.programming, pages: 352, copies: 3,
      description: 'Поради щодо ремесла розробника: від DRY до автоматизації й роботи в команді.'),
  Book(id: '14', title: 'Коротка історія часу', author: 'Стівен Гокінг', year: 1988, genre: Genre.science, pages: 256, copies: 3,
      description: 'Великий вибух, чорні діри й природа часу — простою мовою.'),
  Book(id: '15', title: 'Sapiens. Людина розумна', author: 'Юваль Ной Харарі', year: 2011, genre: Genre.science, pages: 512, copies: 2,
      description: 'Як вид Homo sapiens опинився на вершині: когнітивна, аграрна й наукова революції.'),
  Book(id: '16', title: 'Космос', author: 'Карл Саган', year: 1980, genre: Genre.science, pages: 400, copies: 2,
      description: 'Подорож від атомів до галактик і роздуми про місце людини у Всесвіті.'),
  Book(id: '17', title: 'Гобіт', author: 'Дж. Р. Р. Толкін', year: 1937, genre: Genre.fantasy, pages: 320, copies: 4,
      description: 'Більбо Беґінс вирушає з гномами по скарб дракона Смоґа.'),
  Book(id: '18', title: 'Чарівник Земномор\'я', author: 'Урсула Ле Ґуїн', year: 1968, genre: Genre.fantasy, pages: 224, copies: 2,
      description: 'Юний чарівник Гед випускає в світ тінь і мусить її наздогнати.'),
];

Book? findBook(String id) {
  for (final b in catalog) {
    if (b.id == id) return b;
  }
  return null;
}
