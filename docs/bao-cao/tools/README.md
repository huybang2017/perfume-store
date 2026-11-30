# Sinh lại BaoCao-DoAn.docx

Chỉ cần khi sửa nội dung trong các tệp Markdown. Nếu sửa trực tiếp trong Word thì không dùng đến (sinh lại sẽ **ghi đè** các chỗ đã điền tay).

Cần: Node.js, Python 3 với `python-docx`, Microsoft Edge, và Microsoft Word hoặc WPS Writer. Chạy trong thư mục `docs/bao-cao/tools` (PowerShell).

Cài thư viện dựng sơ đồ (không đưa `node_modules` vào bài nộp):

```powershell
npm install --no-save playwright-core@1 mermaid@12
```

Dựng ảnh sơ đồ Mermaid:

```powershell
node render-mermaid.js "$env:TEMP\so-do-bao-cao"
```

Ghép các chương thành tệp Word:

```powershell
python build_docx.py "$env:TEMP\so-do-bao-cao"
```

Cập nhật mục lục, danh mục hình và bảng (trên một bản sao), rồi ghi đè bản chính:

```powershell
Copy-Item ..\BaoCao-DoAn.docx "$env:TEMP\bao-cao.docx" -Force
```

```powershell
powershell -ExecutionPolicy Bypass -File update-fields.ps1 -Docx "$env:TEMP\bao-cao.docx"
```

```powershell
python finalize.py "$env:TEMP\bao-cao.docx" ..\BaoCao-DoAn.docx
```

Trang bìa và biên bản đánh giá được khai báo trong `build_docx.py`; các chương và phụ lục lấy từ các tệp `01-*.md` đến `13-*.md`.
