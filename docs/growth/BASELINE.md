---
slug: growth-baseline
status: draft
---
# 측정 기준선

기준일: 2026-11-16 (App Store·Google Play 1.0 출시 당일)
분석도구 수집 시작일: **없음** — 외부 분석도구를 붙이지 않았다. 아래 값은 서버 DB(`snowvill_*`)에서 직접 센 것이다.

| 지표 | 값 | 비고 |
|---|---|---|
| 만든 마을 (전체) | 10 | 2026-11-09 ~ 11-16. 대부분 개발·심사용으로 추정 (만든 사람 8명) |
| **월 신규 마을** | 10 | ← 유입 효과의 기준. 출시 전 테스트가 섞여 있다 |
| 친구가 1명이라도 입주한 마을 | **0 / 10** | 모든 마을이 집 1채(만든 사람 본인)뿐이다 |
| 결제 | 5건 | 심사·테스트 결제로 추정 |
| 1회만 쓰고 떠나는 비율 | 측정 불가 | 방문 기록이 없다 |
| 채널별 유입 | 측정 불가 | 링크의 `src` 를 서버에 남기지 않는다 (앱 초대 링크만 `src=invite_app` 을 붙이고 웹은 버린다) |

## 지금 판단에 쓰는 숫자

**핵심 고리(만들기 → 초대 → 친구 입주)가 실제로 한 번도 관찰되지 않았다.**
이 서비스는 친구가 들어와야 값이 생긴다. 유입보다 이 고리를 재는 것이 먼저다.

## 재측정

| 날짜 | 마을 | 친구 입주 마을 | 비고 |
|---|---|---|---|
| 2026-11-16 | 10 | 0 | 출시일 |
| 2026-11-22 | 14 | 0 | 최근 6일 신규 6 (대부분 개발·시험용 추정, 시험 마을은 지움). 채널 src 기록 1건(invite_seat). 외부 게시 0건 |

> **1주 미만 변화는 노이즈다.** 유입 지표로 판단하지 않는다.

## 채널별로 세는 법 (2026-11-16부터)

게시 링크에 `?src=<channels.yaml id>` 를 붙인다 (예: `https://snow.mkideabox.com/v/?id=demo&src=naver_blog`).
웹이 그 브라우저가 **처음** 들고 온 값을 `snowvill_sources` 에 남긴다. 웹 초대 링크는 `invite_copy`/`invite_share` 를 이미 붙인다.
앱 설치는 스토어를 거치므로 채널로 셀 수 없다.

```sql
select s.src,
       count(distinct v.id) as villages,
       count(distinct h.id) filter (where h.village_id not in (select id from snowvill_villages where created_by = h.created_by)) as moved_in_elsewhere
from snowvill_sources s
left join snowvill_villages v on v.created_by = s.install_id
left join snowvill_houses h on h.created_by = s.install_id
group by 1 order by 2 desc;
```
