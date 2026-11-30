# AGENTS.md

本仓库是一组独立的单页 HTML（家庭小课堂、小工具），没有构建步骤，直接用浏览器打开即可。

## 页面要求

- 每个页面是一个自包含的 `.html` 文件：CSS、JS 写在页面内，图片以 base64 `data:` URI 内嵌，不引用仓库里的 `images/` 等外部目录。
- 页面使用中文，`<html lang="zh-CN">`，带 `<meta name="viewport">` 以适配手机。
- `<title>` 写清页面主题，索引里的标题以它为准。
- 新页面的视觉风格尽量与现有页面一致（暖色纸张背景、橙色强调色、PingFang SC 等中文字体）。

## 新增、删除或重命名页面时

以下三处必须同步更新：

1. `index.html`：在对应分组（「家庭小课堂」或「实用工具」）里增删卡片，卡片包含图标、标题、一句简介和文件名；同时更新底部的「共 N 个页面」。
2. `README.md`：在对应分组下增删链接。链接使用 GitHub Pages 地址 `https://lhtin.github.io/html/<文件名>`，中文文件名需 URL 编码（如 `壁虎小课堂.html` → `%E5%A3%81%E8%99%8E%E5%B0%8F%E8%AF%BE%E5%A0%82.html`，可用 `python3 -c "import urllib.parse;print(urllib.parse.quote('文件名.html'))"` 生成）。
3. 如需新的分组，`index.html` 与 `README.md` 要同时添加。

## 提交

- 提交信息使用中文，简要说明改了哪些页面。
- 直接提交到 `main` 分支并推送到 `origin`。
