
import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import { GoogleGenAI } from "@google/genai";

dotenv.config();

const app = express();
const PORT = 3000;

// MARK: - API 키 확인

if (!process.env.GEMINI_API_KEY) {
    throw new Error(
        "GEMINI_API_KEY가 설정되지 않았습니다."
    );
}

// MARK: - Gemini 연결

const ai = new GoogleGenAI({
    apiKey: process.env.GEMINI_API_KEY,
    httpOptions: {
        timeout: 90000
    }
});

// 기존에 사용하던 Gemini 모델 유지
const GEMINI_MODEL = "gemini-3.5-flash-lite";

// MARK: - 서버 기본 설정

app.use(cors());

app.use(express.json({
    limit: "2mb"
}));

// MARK: - 서버 작동 확인

app.get("/", (req, res) => {
    res.json({
        message: "NoteMaster AI Server is running!"
    });
});

// =====================================================
// MARK: - 1. Gemini 필기 요약 API
// =====================================================

app.post("/api/summarize", async (req, res) => {

    console.log("===== AI 요약 요청 수신 =====");

    try {

        const { text } = req.body ?? {};

        if (
            typeof text !== "string" ||
            !text.trim()
        ) {
            return res.status(400).json({
                success: false,
                error: "분석할 필기 내용이 없습니다."
            });
        }

        const prompt = `
너는 대학생을 위한 전문 학습 도우미 AI야.

다음은 학생이 수업 시간에 작성한 필기 내용이야.

[필기 내용]
${text}

다음 항목을 한국어로 정리해 줘.

1. 단원 제목
2. 전체 핵심 요약
3. 중요 용어와 정의
4. 시험 핵심 포인트 TOP 3
5. 학생이 반드시 기억해야 할 내용

반드시 제공된 필기 내용을 중심으로 분석해.
필기에 없는 사실을 임의로 만들어 내지 마.
불확실한 부분은 불확실하다고 표시해.
`;

        console.log("Gemini 요약 API 요청 시작");

        const response = await ai.models.generateContent({
            model: GEMINI_MODEL,
            contents: prompt,
            config: {
                maxOutputTokens: 4096,
                thinkingConfig: {
                    thinkingLevel: "MINIMAL"
                }
            }
        });

        console.log("Gemini 요약 API 응답 완료");

        const summary = response.text?.trim();

        if (!summary) {
            console.error(
                "Gemini가 요약 텍스트를 반환하지 않았습니다."
            );

            return res.status(502).json({
                success: false,
                error: "Gemini가 요약 내용을 반환하지 않았습니다."
            });
        }

        console.log("===== AI 요약 성공 =====");

        return res.json({
            success: true,
            summary: summary
        });

    } catch (error) {

        console.error("===== Gemini 요약 오류 =====");
        console.error(error);

        return res.status(500).json({
            success: false,
            error:
                error.message ||
                "Gemini API 요청 실패"
        });
    }
});

// =====================================================
// MARK: - 2. Gemini AI 퀴즈 생성 API
// =====================================================

app.post("/api/quiz", async (req, res) => {

    console.log("===== AI 퀴즈 생성 요청 수신 =====");

    try {

        // MARK: - Swift 앱에서 전달받은 데이터

        const {
            text,
            count = 5,
            difficulty = "normal"
        } = req.body ?? {};

        // MARK: - 학습 자료 확인

        if (
            typeof text !== "string" ||
            !text.trim()
        ) {
            return res.status(400).json({
                success: false,
                error: "퀴즈를 생성할 학습 자료가 없습니다."
            });
        }

        // MARK: - 문제 개수 확인

        if (
            !Number.isInteger(count) ||
            count < 1 ||
            count > 10
        ) {
            return res.status(400).json({
                success: false,
                error: "문제 개수는 1~10개 사이여야 합니다."
            });
        }

        // MARK: - 난이도 확인

        const allowedDifficulties = [
            "easy",
            "normal",
            "hard"
        ];

        if (!allowedDifficulties.includes(difficulty)) {
            return res.status(400).json({
                success: false,
                error: "올바르지 않은 퀴즈 난이도입니다."
            });
        }

        // MARK: - 난이도별 출제 기준

        const difficultyInstructions = {

            easy: `
난이도: 쉬움

- 기본 개념과 핵심 용어를 중심으로 출제한다.
- 학습 자료에 직접 제시된 정의를 묻는다.
- 복잡한 응용이나 심화 분석 문제는 피한다.
- 처음 공부하는 학생도 풀 수 있는 수준으로 작성한다.
`,

            normal: `
난이도: 보통

- 개념의 이해 여부를 확인하는 문제를 출제한다.
- 서로 다른 개념의 특징을 비교한다.
- 학습 자료에 근거한 간단한 응용 문제를 포함한다.
- 대학생의 일반적인 시험 수준으로 작성한다.
`,

            hard: `
난이도: 어려움

- 단순 암기보다 개념의 깊은 이해를 평가한다.
- 여러 개념을 연결하여 분석하는 문제를 출제한다.
- 학습 자료에 근거한 상황 분석 문제를 포함한다.
- 정답과 오답을 구분하기 위해 세밀한 이해가 필요하도록 작성한다.
`
        };

        const difficultyInstruction =
            difficultyInstructions[difficulty];

        // MARK: - Gemini 퀴즈 생성 프롬프트

        const prompt = `
너는 대학생을 위한 전문 AI 시험 출제 도우미야.

아래 학습 자료를 바탕으로
객관식 4지선다형 예상 시험 문제를
정확히 ${count}개 생성해 줘.

[학습 자료 시작]
${text}
[학습 자료 끝]

[문제 출제 난이도]
${difficultyInstruction}

다음 규칙을 반드시 지켜.

1. 모든 문제는 한국어로 작성한다.
2. 학습 자료에 포함된 내용을 중심으로 출제한다.
3. 학습 자료에 없는 사실을 임의로 만들어 내지 않는다.
4. 각 문제에는 정확히 4개의 보기가 있어야 한다.
5. 정답은 반드시 하나여야 한다.
6. 문제는 서로 중복되지 않도록 한다.
7. 정답 해설은 학생이 이해하기 쉽게 작성한다.
8. correctAnswer는 정답 보기의 배열 인덱스다.
9. correctAnswer는 0, 1, 2, 3 중 하나여야 한다.
10. id는 1부터 시작하는 연속된 정수로 작성한다.
11. 정답 번호가 한 위치에만 몰리지 않도록 한다.
12. JSON 이외의 설명이나 Markdown 코드를 출력하지 않는다.

응답 JSON 구조:

{
  "title": "학습 자료에 맞는 퀴즈 제목",
  "questions": [
    {
      "id": 1,
      "question": "문제 내용",
      "options": [
        "첫 번째 보기",
        "두 번째 보기",
        "세 번째 보기",
        "네 번째 보기"
      ],
      "correctAnswer": 0,
      "explanation": "정답에 대한 해설"
    }
  ]
}
`;

        console.log("Gemini 퀴즈 생성 요청 시작");

        console.log("선택 난이도:", difficulty);
        console.log("문제 개수:", count);

        // MARK: - Gemini API 호출

        const response = await ai.models.generateContent({

            model: GEMINI_MODEL,

            contents: prompt,

            config: {

                maxOutputTokens: 8192,

                responseMimeType: "application/json",

                responseSchema: {
                    type: "OBJECT",

                    properties: {

                        title: {
                            type: "STRING"
                        },

                        questions: {
                            type: "ARRAY",

                            items: {
                                type: "OBJECT",

                                properties: {

                                    id: {
                                        type: "INTEGER"
                                    },

                                    question: {
                                        type: "STRING"
                                    },

                                    options: {
                                        type: "ARRAY",

                                        items: {
                                            type: "STRING"
                                        }
                                    },

                                    correctAnswer: {
                                        type: "INTEGER"
                                    },

                                    explanation: {
                                        type: "STRING"
                                    }
                                },

                                required: [
                                    "id",
                                    "question",
                                    "options",
                                    "correctAnswer",
                                    "explanation"
                                ]
                            }
                        }
                    },

                    required: [
                        "title",
                        "questions"
                    ]
                },

                thinkingConfig: {
                    thinkingLevel: "MINIMAL"
                }
            }
        });

        console.log("Gemini 퀴즈 생성 응답 완료");

        // MARK: - 응답 텍스트 확인

        const responseText = response.text?.trim();

        if (!responseText) {
            return res.status(502).json({
                success: false,
                error: "Gemini가 퀴즈를 반환하지 않았습니다."
            });
        }

        // MARK: - JSON 변환

        let quiz;

        try {
            quiz = JSON.parse(responseText);

        } catch (parseError) {

            console.error("퀴즈 JSON 변환 실패");
            console.error(parseError);

            return res.status(502).json({
                success: false,
                error: "AI 퀴즈 응답을 해석하지 못했습니다."
            });
        }

        // MARK: - 퀴즈 구조 검증

        if (
            !quiz ||
            typeof quiz.title !== "string" ||
            !quiz.title.trim() ||
            !Array.isArray(quiz.questions) ||
            quiz.questions.length !== count
        ) {
            return res.status(502).json({
                success: false,
                error: "AI가 올바른 개수의 문제를 생성하지 못했습니다."
            });
        }

        const isValidQuiz = quiz.questions.every(
            (question, index) => {

                return (
                    question.id === index + 1 &&

                    typeof question.question === "string" &&
                    question.question.trim().length > 0 &&

                    Array.isArray(question.options) &&
                    question.options.length === 4 &&

                    question.options.every(
                        option =>
                            typeof option === "string" &&
                            option.trim().length > 0
                    ) &&

                    Number.isInteger(
                        question.correctAnswer
                    ) &&

                    question.correctAnswer >= 0 &&
                    question.correctAnswer <= 3 &&

                    typeof question.explanation === "string" &&
                    question.explanation.trim().length > 0
                );
            }
        );

        if (!isValidQuiz) {
            return res.status(502).json({
                success: false,
                error: "AI가 생성한 문제 형식이 올바르지 않습니다."
            });
        }

        // MARK: - 정상적인 퀴즈 반환

        console.log("===== AI 퀴즈 생성 성공 =====");

        console.log("퀴즈 제목:", quiz.title);
        console.log("문제 개수:", quiz.questions.length);
        console.log("난이도:", difficulty);

        return res.json({
            success: true,
            quiz: quiz
        });

    } catch (error) {

        console.error("===== Gemini 퀴즈 생성 오류 =====");
        console.error(error);

        return res.status(500).json({
            success: false,
            error:
                error.message ||
                "AI 퀴즈 생성 중 오류가 발생했습니다."
        });
    }
});

// =====================================================
// MARK: - 서버 실행
// =====================================================

app.listen(PORT, "0.0.0.0", () => {

    console.log(
        `NoteMaster AI Server: http://localhost:${PORT}`
    );

    console.log("AI 요약 API: POST /api/summarize");

    console.log("AI 퀴즈 API: POST /api/quiz");
});
