// Скриншоти для кожного пункту «Що показати» (ПР7, варіант 1).
// Запуск: node flutter_run_shots.js <проєкт> tool/scenario.js
module.exports = async ({ page, shot, wait }) => {
  const base = page.url().split('#')[0];
  const sem = async () => { await page.evaluate(() => { const p = document.querySelector('flt-semantics-placeholder'); if (p) p.click(); }).catch(() => {}); await wait(600); };
  const click = async (name, exact = false) => {
    const re = exact ? new RegExp('^' + name + '$') : new RegExp(name);
    const roles = ['button', 'tab', 'link', 'checkbox', 'radio', 'option', 'menuitem'].map(r => page.getByRole(r, { name: re }));
    for (const loc of [...roles, page.getByText(re), page.locator('flt-semantics').filter({ hasText: re })]) {
      if (await loc.count()) { await loc.first().click({ timeout: 5000 }); await wait(1300); return; }
    }
    throw new Error('не знайдено: ' + name);
  };
  const type = async (label, text) => {
    await page.mouse.click(400, 830); await wait(300);
    await page.getByRole('textbox', { name: new RegExp(label) }).click(); await wait(700);
    await page.keyboard.type(text, { delay: 35 }); await wait(500);
  };
  const open = async (hash) => { await page.goto(base + '#' + hash, { waitUntil: 'load' }); await page.waitForSelector('flutter-view, flt-glass-pane', { timeout: 60000 }); await wait(3500); await sem(); };

  // 1. Каталог і фільтр за жанром (?genre=)
  await shot('01_catalog');
  await click('Програмування', true); await shot('02_filter_genre');
  // 2. Книга → Профіль → назад: книга на місці
  await click('Чистий код'); await shot('03_book_opened');
  await click('Профіль'); await shot('04_profile_tab');
  await click('Каталог', true); await shot('05_back_book_kept');
  // 3. Бронювання без входу → вхід → автоматичне повернення
  await click('Забронювати'); await shot('06_guard_login');
  await type('Ім', 'Вадим Бойко'); await type('квитка', '430017');
  await click('Увійти', true); await shot('07_returned_to_reserve');
  // 4. Повернення дати через push/pop
  await click('Обрати дату'); await click('21 днів'); await shot('08_return_date_picker');
  await click('Готово', true); await shot('09_date_returned');
  // 5. PopScope з незбереженими змінами
  await type('Коментар', 'Заберу після пар');
  await click('Back').catch(() => click('Назад'));
  await shot('10_popscope_confirm');
  await click('Залишитися');
  await click('Підтвердити бронювання'); await shot('11_reserved');
  await click('Мої книги'); await shot('12_my_books');
  // 6. Deep link: адреса /catalog/book/14 відкривається напряму, «Назад» — у каталог
  await open('/catalog/book/14'); await shot('13_deeplink_book');
  await click('Back').catch(() => click('Назад')); await shot('14_deeplink_back_catalog');
  // 7. errorBuilder
  await open('/no/such/page'); await shot('15_not_found');
};
