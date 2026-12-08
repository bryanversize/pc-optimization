// Настройка Chrome на экономию памяти. Запускать при ЗАКРЫТОМ Chrome: node chrome-tune.js
// Делает копии файлов с окончанием .bak-claude. Видео и аппаратное ускорение не трогает.
const fs = require('fs');
const path = require('path');
const root = path.join(process.env.LOCALAPPDATA, 'Google', 'Chrome', 'User Data');

function edit(file, fn) {
  if (!fs.existsSync(file)) return console.log('нет файла', file);
  fs.copyFileSync(file, file + '.bak-claude');
  const j = JSON.parse(fs.readFileSync(file, 'utf8'));
  fn(j);
  fs.writeFileSync(file, JSON.stringify(j));
  console.log('ok', file);
}
const set = (o, keys, v) => { let x = o; keys.slice(0, -1).forEach(k => (x = x[k] ??= {})); x[keys.at(-1)] = v; };

edit(path.join(root, 'Local State'), j => {
  set(j, ['background_mode', 'enabled'], false);                     // не работать в фоне после закрытия
  set(j, ['performance_tuning', 'high_efficiency_mode', 'state'], 2); // экономия памяти включена
  set(j, ['performance_tuning', 'memory_saver_mode', 'aggressiveness'], 2); // максимальный режим
});

for (const p of fs.readdirSync(root).filter(d => d === 'Default' || d.startsWith('Profile '))) {
  edit(path.join(root, p, 'Preferences'), j => {
    set(j, ['net', 'network_prediction_options'], 2); // без предзагрузки страниц
    set(j, ['session', 'restore_on_startup'], 1);     // открывать вкладки с прошлого раза
  });
}
