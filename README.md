## 프로젝트 개요

본 프로젝트는 **AWS CloudTrail 로그를 기반으로**,
단일 이벤트가 아닌 **API 호출 시퀀스를 ‘행동 문법(Behavior Grammar)’으로 해석**하는
UEBA(User and Entity Behavior Analytics) 실험 프로젝트이다.

기존의 룰 기반 탐지는 개별 이벤트의 조건 일치 여부에 의존하기 때문에,
공격자의 사전 정찰 단계나 정상 행위와 유사한 관리 행위를 구분하는 데 한계가 있다.
본 프로젝트는 이러한 한계를 보완하기 위해,
**정상 사용자 행동의 문법적 패턴을 먼저 정의하고 학습하는 것**을 목표로 한다.

---

## 접근 방식

본 프로젝트는 모든 API 호출을 실시간으로 감시하거나
이벤트 단위로 이상 여부를 판단하지 않는다.

대신, 공격자와 정상 사용자의 차이가 가장 먼저 드러나는
**‘초기 세션(initial session)의 행동 문법’**에 집중한다.

이를 위해 정상 사용자 시나리오를 사전에 정의하고,
해당 시나리오가 생성하는 **CloudTrail API 호출 체인을 하나의 행동 단위로 묶어 모델링**한다.
이 체인은 단일 이벤트가 아닌, **순서와 맥락을 포함한 행동 시퀀스**로 해석된다.

---

## 정상 사용자 행동 시나리오 v1

### S3 태그 관리 세션

다음은 본 프로젝트에서 정의한 정상 사용자 행동 시나리오의 초기 버전이다.

1. S3 버킷 목록 조회
   (관리 대상 리소스 탐색)

2. 대상 버킷의 현재 태그 조회
   (변경 전 상태 확인)

3. `Env=dev` 태그 추가 또는 수정
   (관리 목적의 설정 변경)

4. 태그 재확인
   (변경 결과 검증)

이 시나리오는 개별 API 호출의 발생 여부가 아닌,
**API 호출의 순서, 역할, 관리 의도를 포함한 ‘기준 문법(reference grammar)’**으로 사용된다.

---

## 인프라 구성 및 실험 환경

본 프로젝트의 모든 인프라 구성은 **Terraform**을 통해 정의되었다.

이는 단순한 자동화를 위한 선택이 아니라,
CloudTrail, S3, KMS 등 보안 로그 파이프라인의 **상태(state)를 코드로 고정**함으로써
동일한 환경에서 반복 가능한 실험을 수행하기 위함이다.

Terraform을 통해 인프라는 일회성 설정이 아닌,
**행동 문법 실험을 위한 설계 요소의 일부로 관리**된다.

### 인프라 구성 요약

본 실험 환경은 AWS 상에서 다음과 같은 로그 수집 파이프라인으로 구성된다.

- **AWS CloudTrail**
  - 관리 이벤트(Management Events)만 수집
  - API 호출 단위의 로그 생성

- **Amazon S3**
  - CloudTrail 로그 저장소
  - 실험용 버킷과 로그 버킷 분리
  - 로그 무결성 및 반복 실험을 위한 버전 관리 적용

- **AWS KMS**
  - CloudTrail 로그 암호화를 위한 고객 관리형 키(CMK)
  - 로그 기밀성 및 보안 설정 실험 목적

- **Terraform**
  - 위 리소스들의 생성 및 설정 상태를 코드로 정의
  - 동일 환경에서 반복 가능한 행동 문법 실험을 보장

### Session Definition (v1)

CloudTrail Records are grouped into sessions by `userIdentity.arn`.
Events are split into a new session when the time gap between consecutive events exceeds 10 minutes.
Within each session, `eventName` is used as the behavior token, while `sourceIPAddress` and target resource info are stored as auxiliary features.

