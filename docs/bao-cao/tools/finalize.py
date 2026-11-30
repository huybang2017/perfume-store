"""Xóa tên người dùng mà trình soạn thảo tự ghi vào thuộc tính tệp, rồi lưu vào đích.

    python finalize.py <tệp đã cập nhật trường.docx> <tệp đích.docx>
"""
import sys

from docx import Document

document = Document(sys.argv[1])
props = document.core_properties
props.author = ''
props.last_modified_by = ''
document.save(sys.argv[2])
print('saved', sys.argv[2])
