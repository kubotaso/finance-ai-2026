# retirement_housework フォルダで実行します。
for (dir in c("data/derived", "figures", "tables")) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
}

steps <- c("get_atus", "read_psid", "psid", "compare_psid",
           "read_atus", "atus", "weekdays", "figures")
for (step in steps) {
  source(file.path("R", paste0(step, ".R")), local = new.env(parent = globalenv()),
         encoding = "UTF-8")
}
