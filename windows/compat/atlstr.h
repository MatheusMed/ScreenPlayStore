// Substitui o <atlstr.h> do Visual Studio para o flutter_secure_storage, que
// usa apenas CA2W e CW2A. Assim o build não exige o componente ATL.
#pragma once

#include <windows.h>

#include <string>

class CA2W {
 public:
  explicit CA2W(const char* text) {
    if (text == nullptr) return;
    const int size = ::MultiByteToWideChar(CP_ACP, 0, text, -1, nullptr, 0);
    if (size <= 0) return;
    value_.resize(size);
    ::MultiByteToWideChar(CP_ACP, 0, text, -1, value_.data(), size);
    m_psz = value_.data();
  }
  CA2W(const CA2W&) = delete;
  CA2W& operator=(const CA2W&) = delete;
  operator wchar_t*() const { return m_psz; }

 private:
  std::wstring value_;

 public:
  wchar_t* m_psz = value_.data();
};

class CW2A {
 public:
  explicit CW2A(const wchar_t* text) {
    if (text == nullptr) return;
    const int size = ::WideCharToMultiByte(CP_ACP, 0, text, -1, nullptr, 0,
                                           nullptr, nullptr);
    if (size <= 0) return;
    value_.resize(size);
    ::WideCharToMultiByte(CP_ACP, 0, text, -1, value_.data(), size, nullptr,
                          nullptr);
    m_psz = value_.data();
  }
  CW2A(const CW2A&) = delete;
  CW2A& operator=(const CW2A&) = delete;
  operator char*() const { return m_psz; }

 private:
  std::string value_;

 public:
  char* m_psz = value_.data();
};
