package main

import (
 "fmt"
 "os"
 "os/exec"
 "path/filepath"
)

func main() {
 exe, err := os.Executable()
 if err != nil { panic(err) }
 root := filepath.Dir(exe)
 target := filepath.Join(root, "VirtualDesktop.Streamer.exe")
 if _, err := os.Stat(target); err != nil {
  fmt.Println("未找到 VirtualDesktop.Streamer.exe")
  fmt.Println("请将 VD汉化补丁.exe 放入 Virtual Desktop Streamer 根目录。")
  return
 }
 script := filepath.Join(root, "VD汉化补丁.ps1")
 cmd := exec.Command("powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", script, "-Root", root)
 cmd.Stdout=os.Stdout; cmd.Stderr=os.Stderr; cmd.Stdin=os.Stdin
 if err := cmd.Run(); err != nil { fmt.Println(err) }
}
