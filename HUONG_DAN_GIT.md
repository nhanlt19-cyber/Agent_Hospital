# Hướng Dẫn Thêm File vào Git và Push lên GitHub

## Vấn Đề: File `test_ollama_connection.py` không xuất hiện trên GitHub

Có một số lý do khiến file không xuất hiện trên GitHub:

1. **File chưa được add vào git**
2. **File bị ignore bởi `.gitignore`**
3. **File chưa được commit**
4. **File chưa được push**

## Giải Pháp

### Bước 1: Kiểm tra file có tồn tại không

```bash
# Kiểm tra file có tồn tại
ls test_ollama_connection.py
# hoặc trên Windows PowerShell
Test-Path test_ollama_connection.py
```

### Bước 2: Kiểm tra git status

```bash
# Kiểm tra trạng thái git
git status

# Kiểm tra file cụ thể
git status test_ollama_connection.py
```

### Bước 3: Kiểm tra .gitignore

```bash
# Xem nội dung .gitignore
cat .gitignore
# hoặc trên Windows
Get-Content .gitignore

# Kiểm tra xem file có bị ignore không
git check-ignore -v test_ollama_connection.py
```

Nếu file bị ignore, bạn cần:
- Xóa dòng ignore trong `.gitignore`, hoặc
- Thêm exception: `!test_ollama_connection.py`

### Bước 4: Add file vào git

```bash
# Add file cụ thể
git add test_ollama_connection.py

# Hoặc add tất cả file mới
git add .

# Kiểm tra lại
git status
```

### Bước 5: Commit file

```bash
git commit -m "Add test_ollama_connection.py script"
```

### Bước 6: Push lên GitHub

```bash
# Push lên remote
git push origin main
# hoặc
git push origin master
```

## Nếu Repository Chưa Được Khởi Tạo

Nếu bạn chưa khởi tạo git repository:

```bash
# Khởi tạo git repository
git init

# Add remote repository (thay URL bằng URL của bạn)
git remote add origin https://github.com/username/repository.git

# Add tất cả file
git add .

# Commit
git commit -m "Initial commit with Ollama support"

# Push lên GitHub
git push -u origin main
```

## Kiểm Tra File Đã Được Push Chưa

Sau khi push, kiểm tra trên GitHub:
1. Vào repository trên GitHub
2. Tìm file `test_ollama_connection.py` trong danh sách file
3. Hoặc search trong repository: `test_ollama`

## Lệnh Nhanh (Tất Cả Trong Một)

```bash
# Kiểm tra và add file
git status
git add test_ollama_connection.py
git commit -m "Add test_ollama_connection.py"
git push origin main
```

## Troubleshooting

### File vẫn không xuất hiện sau khi push

1. **Kiểm tra branch đúng chưa:**
```bash
git branch
git push origin <branch-name>
```

2. **Kiểm tra remote:**
```bash
git remote -v
```

3. **Force push (cẩn thận!):**
```bash
git push origin main --force
```

### File bị ignore

Nếu file bị ignore, thêm vào `.gitignore`:
```
# Thêm dòng này vào cuối .gitignore
!test_ollama_connection.py
```

Sau đó:
```bash
git add -f test_ollama_connection.py
git commit -m "Add test_ollama_connection.py"
git push
```

## Lưu Ý

- Luôn kiểm tra `git status` trước khi commit
- Đảm bảo file không nằm trong `.gitignore`
- Kiểm tra bạn đang ở đúng branch trước khi push

