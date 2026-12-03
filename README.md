
# 📚 NoteMaster AI

## 1. 프로젝트 소개

NoteMaster AI는 Google Gemini AI와 OCR 기술을 활용한
iOS 기반 스마트 학습 자료 관리 및 맞춤형 학습 지원 애플리케이션입니다.

사용자가 학습 자료를 직접 촬영하거나 사진을 업로드하면
OCR 기술을 통해 텍스트를 추출하고, Gemini AI를 활용하여
학습 자료를 분석하고 핵심 내용을 정리합니다.

또한 AI 퀴즈 생성, 오답노트, 학습 통계, 학습 목표 설정,
학습 캘린더 및 PDF 변환 기능을 제공하여
사용자가 체계적이고 효율적으로 학습할 수 있도록 지원합니다.

---

## 2. 개발 배경 및 목적

기존 학습 방식은 많은 양의 학습 자료를 직접 정리하고,
시험 대비 문제를 스스로 제작해야 한다는 불편함이 있습니다.

NoteMaster AI는 이러한 문제를 해결하기 위해 개발되었습니다.

- 학습 자료 정리 시간 단축
- AI 기반 핵심 내용 분석 및 요약
- 사용자 맞춤형 퀴즈를 통한 반복 학습
- 오답 분석을 통한 취약 부분 개선
- 학습 기록 및 목표 관리를 통한 학습 습관 형성
- PDF 변환을 통한 학습 자료 활용성 향상

---

## 3. 주요 기능

### 📷 학습 자료 촬영 및 이미지 업로드

- 카메라를 이용한 학습 자료 촬영
- 사진 보관함에서 이미지 선택
- OCR 기반 이미지 내 텍스트 추출

### 🤖 Gemini AI 학습 자료 분석

- 추출된 텍스트를 기반으로 AI 분석 수행
- 학습 자료의 핵심 내용 요약
- 학습 자료 정리 및 저장

### 📁 학습 자료 및 과목 관리

- 과목별 학습 자료 분류
- 학습 자료 저장 및 조회
- 저장된 자료 검색 및 삭제
- SwiftData 기반 로컬 데이터 관리

### 📝 AI 맞춤형 퀴즈 생성

- 저장된 학습 자료를 기반으로 퀴즈 자동 생성
- 쉬움, 보통, 어려움 난이도 선택
- 문제 개수 설정
- 객관식 4지선다형 문제 제공
- 자동 채점 및 정답 해설 제공

### ❌ 오답노트 및 복습

- 틀린 문제 자동 저장
- 정답 및 해설 확인
- 오답 문제 다시 풀기
- 오답 중심 집중 학습
- 복습 완료 상태 관리

### 📊 학습 통계

- 전체 퀴즈 학습 기록 확인
- 평균 점수 및 최고 점수 분석
- 정답률 및 오답률 분석
- 기간별 학습 활동 시각화
- 오답 복습 진행률 확인

### 🎯 학습 목표 관리

- 일일 퀴즈 학습 목표 설정
- 목표 달성 진행률 확인
- 일일 학습 목표 달성 여부 표시

### 🔥 연속 학습 기록

- 현재 연속 학습 일수 확인
- 최장 연속 학습 기록 확인
- 최근 학습 활동 확인

### 📅 학습 캘린더

- 날짜별 학습 기록 확인
- 월별 학습 현황 분석
- 일일 학습 목표 달성 여부 확인
- 날짜별 완료 퀴즈 및 점수 확인

### 📄 PDF 변환 및 저장

- 저장된 학습 자료를 PDF 파일로 변환
- AI 분석 결과를 문서 형태로 활용
- iOS 파일 앱에 PDF 저장
- 저장된 PDF 파일 열람 및 공유

---

## 4. 기술 스택

| 구분 | 사용 기술 |
| --- | --- |
| 개발 언어 | Swift, JavaScript |
| iOS 개발 환경 | Xcode |
| 사용자 인터페이스 | SwiftUI |
| 데이터 관리 | SwiftData |
| 이미지 텍스트 인식 | OCR |
| 인공지능 | Google Gemini API |
| 백엔드 서버 | Node.js |
| 데이터 통신 | HTTP, REST API, JSON |
| 데이터 시각화 | Swift Charts |
| 문서 생성 | PDF Export |
| 버전 관리 | Git, GitHub |

---

## 5. 시스템 아키텍처

```mermaid
flowchart TD
    A[사용자] --> B[NoteMaster AI iOS App]
    B --> C[카메라 및 이미지 업로드]
    C --> D[OCR 텍스트 추출]
    D --> E[Node.js Backend Server]
    E --> F[Google Gemini API]
    F --> E
    E --> G[AI 분석 및 퀴즈 결과]
    G --> B
    B --> H[SwiftData 로컬 저장]
    H --> I[학습 자료 관리]
    H --> J[퀴즈 및 오답노트]
    H --> K[학습 통계 및 목표 관리]
    I --> L[PDF 변환 및 저장]
```

iOS 애플리케이션은 Node.js 서버를 통해 Gemini API와 통신합니다.

Gemini API 키를 iOS 소스코드에 직접 저장하지 않고,
서버의 환경변수를 통해 관리하도록 구성하였습니다.

---

## 6. 프로젝트 구조

```text
NoteMaster-AI/
├── NoteMaster AI/
│   ├── GeminiService.swift
│   ├── QuizService.swift
│   ├── StudyResultView.swift
│   ├── StudyStatisticsView.swift
│   ├── StudyGoalView.swift
│   ├── StudyStreakView.swift
│   ├── StudyCalendarView.swift
│   ├── StudyPDFExporter.swift
│   └── 기타 Swift 소스코드
│
├── NoteMaster AI.xcodeproj/
│
├── NoteMasterServer/
│   ├── server.js
│   ├── package.json
│   ├── package-lock.json
│   ├── .env.example
│   └── .gitignore
│
├── NoteMaster-AI-Info.plist
├── .gitignore
└── README.md
```

---

## 7. 프로젝트 실행 방법

### 7-1. 실행 환경

- macOS
- Xcode
- iOS 17 이상을 지원하는 개발 환경
- Node.js 및 npm
- Google Gemini API Key

### 7-2. GitHub 프로젝트 다운로드

```bash
git clone https://github.com/junh226461/NoteMaster-AI.git
cd NoteMaster-AI
```

### 7-3. 백엔드 서버 설정

```bash
cd NoteMasterServer
npm ci
cp .env.example .env
```

생성된 .env 파일에 본인의 Gemini API 키를 입력합니다.

```env
GEMINI_API_KEY=YOUR_GEMINI_API_KEY
```

서버를 실행합니다.

```bash
npm start
```

기본 서버 주소:

```text
http://localhost:3000
```

### 7-4. iOS 애플리케이션 실행

1. Xcode를 실행합니다.
2. NoteMaster AI.xcodeproj 파일을 엽니다.
3. iOS 시뮬레이터를 선택합니다.
4. Node.js 서버가 실행 중인지 확인합니다.
5. Xcode의 Run 버튼을 눌러 앱을 실행합니다.

현재 프로젝트의 AI 서버 연결 주소는
iOS 시뮬레이터 환경을 기준으로 설정되어 있습니다.

실제 iPhone에서 AI 기능을 실행하려면
접근 가능한 서버 주소 및 네트워크 설정이 필요합니다.

---

## 8. 보안 및 개인정보 관리

- Gemini API 키는 서버 환경변수로 관리
- 실제 API 키가 포함된 .env 파일은 GitHub 업로드 제외
- .env.example을 통한 환경변수 설정 방법 제공
- node_modules 및 불필요한 빌드 파일 업로드 제외
- 학습 자료 및 학습 기록은 SwiftData를 통해 기기에 저장

AI 분석 및 퀴즈 생성 과정에서는 학습 자료의 텍스트가
백엔드 서버와 Gemini API로 전송됩니다.

---

## 9. 기대 효과

- AI를 활용한 효율적인 학습 자료 정리
- 사용자 수준에 맞는 맞춤형 학습
- 반복적인 퀴즈 풀이를 통한 학습 내용 이해
- 오답 복습을 통한 학습 성취도 향상
- 학습 목표 및 기록 관리를 통한 자기주도 학습
- PDF 저장을 통한 학습 자료의 편리한 활용

---

## 10. 프로젝트 개발 결과

NoteMaster AI는 학습 자료 수집부터 AI 분석, 자료 저장,
퀴즈 생성, 오답 복습, 학습 통계, 학습 목표 관리,
PDF 변환까지 하나의 애플리케이션에서 수행할 수 있도록
개발한 AI 기반 통합 학습 지원 서비스입니다.

단순한 학습 자료 요약 애플리케이션을 넘어
사용자의 지속적인 학습 활동을 지원하는 것을 목표로 합니다.

---

## 11. 개발자

- 프로젝트명: NoteMaster AI
- 개발 유형: 개인 프로젝트
- 개발 플랫폼: iOS
- 개발 도구: Xcode
- GitHub: https://github.com/junh226461/NoteMaster-AI

---

## 12. 발표자료

최종 프로젝트 발표자료는 본 GitHub 저장소에
추가로 업로드할 예정입니다.
