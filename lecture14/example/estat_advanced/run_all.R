# estat_advanced を作業フォルダにして実行します。
# figures フォルダの作図用Rを番号順に実行し、output に図と数表を作ります。

scripts <- sort(list.files("figures", pattern = "[.]R$", full.names = TRUE))

for (script in scripts) {
  message(basename(script))
  source(script, local = new.env())
}
