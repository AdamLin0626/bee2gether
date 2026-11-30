import os
import platform
import subprocess
import sys
import tkinter as tk
from tkinter import simpledialog

def run_build():
    current_os = platform.system()
    script_dir = "buildCommand"

    if current_os == "Windows":
        script_path = os.path.join(script_dir, "build.bat")
        print(f"This is Windows OS，call {script_path}...")
        if not os.path.exists(script_path):
            print(f"Error：Didn't find the {script_path} ")
            sys.exit(1)
        subprocess.run([script_path], shell=True, check=True)

    elif current_os == "Darwin":  # Darwin 代表 macOS
        script_path = os.path.join(script_dir, "build.sh")
        print(f"This is macOS ，call {script_path}...")
        if not os.path.exists(script_path):
            print(f"Error：Didn't find the {script_path}")
            sys.exit(1)
        os.chmod(script_path, 0o755)
        subprocess.run([f"./{script_path}"], check=True)

    else:
        print(f"This flow cann't be use on {current_os}")
        sys.exit(1)

def git_push():
    root = tk.Tk()
    root.withdraw()
    root.attributes("-topmost", True)
    
    commit_msg = simpledialog.askstring(
        "Git Commit", 
        "Enter Commit MSG：",
        parent=root
    )
    root.destroy()

    if commit_msg is None:
        print("Git Push is Cancelled")
        return
    
    if not commit_msg.strip():
        commit_msg = "Auto build and deploy"

    print("\n--- Start Git Push ---")
    subprocess.run(["git", "add", "."], check=True)
    subprocess.run(["git", "commit", "-m", commit_msg], check=False)
    subprocess.run(["git", "push", "origin", "master"], check=True)
    print("--- GitHub Push Completely ---")

def show_build_modal():
    result = {"confirmed": False, "push": False}

    root = tk.Tk()
    root.title("Flutter Auto Package")
    root.attributes("-topmost", True)
    root.resizable(False, False)

    # 設定視窗大小並置於螢幕正中央
    win_width = 340
    win_height = 160
    screen_width = root.winfo_screenwidth()
    screen_height = root.winfo_screenheight()
    x = int((screen_width / 2) - (win_width / 2))
    y = int((screen_height / 2) - (win_height / 2))
    root.geometry(f"{win_width}x{win_height}+{x}+{y}")

    # 勾選狀態變數（預設為 False 未勾選；若想預設打勾可改為 True）
    push_var = tk.BooleanVar(value=False)

    # 介面排版
    frame = tk.Frame(root, padx=20, pady=20)
    frame.pack(fill=tk.BOTH, expand=True)

    lbl = tk.Label(frame, text="Click OK to start：", font=("Arial", 11))
    lbl.pack(anchor="w", pady=(0, 10))

    chk = tk.Checkbutton(
        frame, 
        text="Package with Push", 
        variable=push_var,
        font=("Arial", 10)
    )
    chk.pack(anchor="w", pady=(0, 15))

    def on_ok(event=None):
        result["confirmed"] = True
        result["push"] = push_var.get()
        root.destroy()

    def on_cancel(event=None):
        root.destroy()

    # 按鈕區塊
    btn_frame = tk.Frame(frame)
    btn_frame.pack(fill=tk.X)

    btn_cancel = tk.Button(btn_frame, text="Cancal", width=10, command=on_cancel)
    btn_cancel.pack(side=tk.RIGHT, padx=(5, 0))

    btn_ok = tk.Button(btn_frame, text="OK", width=10, command=on_ok)
    btn_ok.pack(side=tk.RIGHT)

    # 支援鍵盤快捷鍵（Enter 確認、Esc 取消）與視窗右上角關閉按鈕
    root.bind("<Return>", on_ok)
    root.bind("<Escape>", on_cancel)
    root.protocol("WM_DELETE_WINDOW", on_cancel)

    root.mainloop()
    return result

def main():
    modal_res = show_build_modal()

    if not modal_res["confirmed"]:
        print("Canceled!")
        sys.exit(0)

    # 執行本地打包
    run_build()

    # 依據勾選狀態決定是否執行 Git Push
    if modal_res["push"]:
        git_push()

    print("\n=== All Done  ===")

if __name__ == "__main__":
    main()
