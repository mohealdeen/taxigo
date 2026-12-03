package main

import (
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"mime"
	"net"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"time"
)

func demoHandler(root string) (http.Handler, error) {
	for _, app := range []string{"passenger", "driver", "admin"} {
		if _, err := os.Stat(filepath.Join(root, "web", app, "index.html")); err != nil {
			return nil, fmt.Errorf("%s files are missing: %w", app, err)
		}
	}
	overview, err := os.ReadFile(filepath.Join(root, "data", "overview.json"))
	if err != nil {
		return nil, fmt.Errorf("simulation data is missing: %w", err)
	}
	if !json.Valid(overview) {
		return nil, errors.New("simulation data is invalid")
	}

	// Windows MIME registrations can vary. CanvasKit needs this exact MIME type.
	for extension, mediaType := range map[string]string{
		".wasm":  "application/wasm",
		".mjs":   "text/javascript; charset=utf-8",
		".woff2": "font/woff2",
	} {
		if err := mime.AddExtensionType(extension, mediaType); err != nil {
			return nil, err
		}
	}

	files := func(app string) http.Handler {
		return http.FileServer(http.Dir(filepath.Join(root, "web", app)))
	}
	mux := http.NewServeMux()
	mux.Handle("GET /passenger/", http.StripPrefix("/passenger", files("passenger")))
	mux.Handle("GET /driver/", http.StripPrefix("/driver", files("driver")))
	mux.HandleFunc("GET /api/overview", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json; charset=utf-8")
		w.Header().Set("Cache-Control", "no-store")
		_, _ = w.Write(overview)
	})
	mux.Handle("GET /", files("admin"))
	return mux, nil
}

func chromePath() (string, error) {
	if chrome, err := exec.LookPath("chrome.exe"); err == nil {
		return chrome, nil
	}
	for _, hive := range []string{"HKCU", "HKLM"} {
		for _, view := range []string{"/reg:64", "/reg:32"} {
			key := hive + `\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe`
			out, err := exec.Command("reg.exe", "query", key, "/ve", view).Output()
			if err != nil {
				continue
			}
			for _, line := range strings.Split(string(out), "\n") {
				if _, value, found := strings.Cut(line, "REG_SZ"); found {
					candidate := strings.Trim(strings.TrimSpace(value), `"`)
					if info, err := os.Stat(candidate); err == nil && info.Mode().IsRegular() {
						return candidate, nil
					}
				}
			}
		}
	}
	for _, name := range []string{"ProgramW6432", "ProgramFiles", "ProgramFiles(x86)", "LOCALAPPDATA"} {
		base := os.Getenv(name)
		if base == "" {
			continue
		}
		candidate := filepath.Join(base, "Google", "Chrome", "Application", "chrome.exe")
		if info, err := os.Stat(candidate); err == nil && info.Mode().IsRegular() {
			return candidate, nil
		}
	}
	return "", errors.New("Google Chrome was not found")
}

func openChrome(urls []string) error {
	path, err := chromePath()
	if err != nil {
		return err
	}
	command := exec.Command(path, append([]string{"--new-window"}, urls...)...)
	if err := command.Start(); err != nil {
		return err
	}
	return command.Process.Release()
}

func run() error {
	serveOnly := flag.Bool("serve-only", false, "start the demo server without opening Chrome")
	flag.Parse()

	executable, err := os.Executable()
	if err != nil {
		return err
	}
	root := filepath.Dir(filepath.Dir(executable))
	handler, err := demoHandler(root)
	if err != nil {
		return err
	}
	listener, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		return err
	}

	base := "http://" + listener.Addr().String()
	urls := []string{base + "/passenger/", base + "/driver/", base + "/"}
	fmt.Println("TaxiGo Web Demo")
	fmt.Println("Passenger:", urls[0])
	fmt.Println("Driver:   ", urls[1])
	fmt.Println("Admin:    ", urls[2])
	fmt.Println("Keep this window open while using the demo. Press Ctrl+C to stop.")
	if !*serveOnly && runtime.GOOS == "windows" {
		if err := openChrome(urls); err != nil {
			fmt.Println("Could not open Chrome automatically:", err)
			fmt.Println("Open the addresses above in Chrome.")
		}
	}
	server := &http.Server{Handler: handler, ReadHeaderTimeout: 5 * time.Second}
	return server.Serve(listener)
}

func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, "TaxiGo:", err)
		os.Exit(1)
	}
}
