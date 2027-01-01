# holychann.github.io

소프트웨어(인프라, 시스템 아키텍처, 안정적인 시스템 구축·운영) 기술 블로그.
Jekyll + Chirpy 테마(gem 방식, `jekyll-theme-chirpy` 7.x), GitHub Pages에 GitHub Actions로 배포한다.
사이트: https://blog.holychan.dev (커스텀 도메인, Cloudflare DNS → GitHub Pages)

## 작업 원칙

- 사용자에게는 한국어로 답한다.
- 글 본문은 사용자가 직접 쓴다. Claude는 설정, 구조, front matter, 문법 변환, 검증, 배포만 맡는다.
  본문 문장·내용은 고치지 않는다. 틀려 보이는 내용은 고치지 말고 알려준다.
- 커밋 메시지는 conventional commit 형식 (`feat:`, `fix:`, `chore:`, `docs:` …).
- GitHub Pages 설정 화면의 Jekyll "Configure" 워크플로는 추가하지 않는다 (`.github/workflows/pages-deploy.yml`과 충돌).

## 로컬 환경

- Ruby는 Homebrew `ruby@3.4`를 쓴다. 기본 `ruby`(4.x)는 Chirpy와 호환되지 않는다.
  모든 Ruby 명령 앞에 `export PATH=/opt/homebrew/opt/ruby@3.4/bin:$PATH`
- Claude의 Bash 셸은 로케일이 US-ASCII라 htmlproofer가 한글 HTML에서 `Encoding::InvalidByteSequenceError`를 낸다.
  `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8`를 같이 설정한다.
- `gh` CLI는 없다. Actions 결과는 공개 API로 확인한다:
  `https://api.github.com/repos/holychann/holychann.github.io/actions/runs?head_sha=<sha>`

```bash
# 로컬 서버 (http://127.0.0.1:4000). 글은 자동 반영, _config.yml 변경 시에는 재시작 필요
bundle exec jekyll s

# CI와 같은 검증 (빌드 결과는 저장소 밖 scratchpad에)
JEKYLL_ENV=production bundle exec jekyll b --disable-disk-cache -d <scratch>/build
bundle exec htmlproofer <scratch>/build --disable-external \
  --ignore-urls "/^http:\/\/127.0.0.1/,/^http:\/\/0.0.0.0/,/^http:\/\/localhost/"
```

배포는 `main` push 때만 돈다 (Build and Deploy 워크플로). 다른 브랜치 push로는 사이트가 바뀌지 않는다.

커스텀 도메인 `blog.holychan.dev`: 도메인은 Cloudflare Registrar, DNS는 `blog` CNAME → `holychann.github.io` (DNS only, 프록시 끔).
도메인 연결은 저장소 Settings → Pages의 Custom domain 값으로 한다. Actions 배포라 `CNAME` 파일은 쓰지 않는다.
`_config.yml`의 `url`과 Custom domain 값은 항상 같아야 한다.

Google Search Console: URL 접두어 속성 `https://blog.holychan.dev/`, HTML 태그 방식으로 인증한다
(`_config.yml`의 `webmaster_verifications.google`). 이 값을 지우면 인증이 풀린다. 사이트맵은 `sitemap.xml`.

댓글: giscus. 이 저장소 Discussions의 `Announcements` 카테고리에 글 경로(`pathname`)별 토론으로 저장된다.
giscus GitHub 앱은 이 저장소에만 설치돼 있다. 슬러그(URL)를 바꾸면 기존 댓글과 연결이 끊긴다.

## 글 발행 절차 ("발행해줘")

초안은 Obsidian 볼트에서 쓰고, 발행본만 이 저장소로 복사한다.

- 볼트: `/Users/holychan/Library/Mobile Documents/iCloud~md~obsidian/Documents`
  - 블로그 초안: `01_블로그/<카테고리>/` (파일명 = `NN_한글 제목`, 이름이 바뀔 수 있으니 매번 찾는다)
    - 폴더는 `스프링`, `데이터베이스`, `보안`, `DevOps`, `아키텍처`, `프로젝트`. 블로그에 발행하는 카테고리와 같은 폴더에 둔다.
    - 번호는 폴더마다 `01`부터 따로 매긴다. 카테고리가 아직 없는 초안은 `01_블로그/` 바로 아래에 두고,
      카테고리가 정해지면 해당 폴더로 옮겨 그 폴더의 다음 번호를 붙인다.
    - 파일 이름을 바꾸면 볼트의 다른 노트에 있는 `[[NN_제목]]` 링크도 함께 고친다.
  - 글 작성 예정 목록(글감 백로그): `01_블로그/00_글 작성 예정 목록.md`. 볼트에만 두고 저장소에는 올리지 않는다.
  - velog에서 옮겨 온 글: `01_벨로그/`
  - 첨부 이미지: `99_Attachments/`
  - 템플릿: `98_Templates/03_Blog.md` (코어 Templates 플러그인, `{{title}}` `{{date}}` 문법)
- 볼트는 저장소 밖이라 세션에 폴더 접근 권한을 먼저 요청해야 한다.
- Obsidian 원본 노트의 문장·내용은 수정하지 않는다.
  단, 문법 오류(예: 닫는 `**` 앞 공백 `**장점: **`)는 발행본과 원본 노트 양쪽에서 고친다 (사용자 요청).
- velog에서 붙여넣은 `velog.velcdn.com` 이미지는 내려받아 `assets/img/posts/<슬러그>/`로 옮기고 경로를 바꾼다.
  `<img src="…velcdn…" width=… style=…>` HTML 태그는 `src`만 로컬 경로로 바꾸고 크기 속성은 두며, `alt`를 추가한다.

순서:

1. 노트를 읽고 front matter 점검 (title, categories, tags, description). 비었거나 이상하면 사용자에게 알린다.
   `description`은 비워 둔 채 발행하지 않는다 (아래 "검색 노출" 참고).
2. 영문 소문자·하이픈 슬러그를 제안하고 **사용자 확인을 한 번 받는다** (URL `/posts/<슬러그>/`로 굳어짐).
3. `_posts/YYYY-MM-DD-<슬러그>.md`로 복사한다.
   - `date`는 발행 시각으로 바꾼다. `+0900` 필수. 현재보다 미래면 목록에 안 나온다.
   - 템플릿의 `#` 가이드 주석 블록은 지운다.
4. 본문에 쓰인 이미지를 `99_Attachments/`에서 `assets/img/posts/<슬러그>/`로 복사한다.
   파일명은 공백 없는 영문으로 바꾼다 (예: `Pasted image 2026….png` → `01-arch.png`).
   복사한 PNG는 용량을 줄인다. 품질이 85 아래로 떨어지는 파일은 원본 그대로 남는다:
   `pngquant --quality=85-98 --speed 1 --strip --skip-if-larger --ext .png --force assets/img/posts/<슬러그>/*.png`
   단, `프로젝트` 카테고리의 표지(`cover.png`)는 줄이지 않는다. 어두운 그라데이션 배경에 얼룩이 생긴다.
   `프로젝트` 표지는 다른 카테고리의 흰 배경 표지 대신, 그 프로젝트의 홈 화면과 공유 이미지에 맞춰 만든다 (사용자 요청).
5. Obsidian 전용 문법을 Chirpy 문법으로 바꾼다.

   | Obsidian | Chirpy |
   | --- | --- |
   | `![[img.png]]` | `![설명](/assets/img/posts/<슬러그>/img.png)` |
   | `![[img.png\|300]]` | `![설명](…){: width="300" }` |
   | `[[노트]]` | 발행된 글이면 `[텍스트](/posts/<슬러그>/)`, 아니면 링크 없이 텍스트 |
   | `> [!tip] 내용` | `> 내용` + 다음 줄 `{: .prompt-tip }` (tip/info/warning/danger) |
   | `==강조==` | `**강조**` |
   | `%%주석%%` | 삭제 |
   | 본문 `# 제목` (h1) | `##` 이하로 (제목은 front matter `title`) |
   | 글/목록 바로 아래 붙은 ` ``` ` 코드 펜스 | 펜스 앞에 빈 줄 추가 (kramdown은 빈 줄이 없으면 코드를 목록·문단 텍스트로 삼킨다) |
   | 1이 아닌 번호로 시작하는 목록 (`2. …`) | 바로 앞 줄에 `{: start="2"}` (kramdown은 시작 번호를 무시하고 1로 매긴다) |
   | 본문에 `{{ }}`·`{% %}` (예: GitHub Actions `${{ secrets.X }}`) | front matter에 `render_with_liquid: false` (Liquid가 빈 문자열로 바꿔 버린다) |

   | 본문의 `<한글…>` (예: `<템플릿 메서드 패턴>`) | `&lt;한글…>` (HTML 태그로 해석돼 글자가 사라진다. 코드 안은 제외) |

   위 네 가지는 kramdown 한계라 발행본에만 적용하고 원본 노트는 고치지 않는다.

6. 위 CI와 같은 검증(프로덕션 빌드 + htmlproofer)을 통과시킨다.
7. 글과 이미지를 커밋하고 `main`에 push한다. 예: `docs: add post on redis pipelining`
8. 링크(`https://blog.holychan.dev/posts/<슬러그>/`)를 전달한다.
   Actions 결과·라이브 페이지 확인은 하지 않는다 (사용자 요청). 사용자가 따로 요청할 때만 확인한다.

## 태그 규칙

- 글당 꼭 필요한 태그만 1~2개 붙인다.
- 제품·기술 이름 대신 범용 주제어를 써서 비슷한 글이 한 태그로 묶이게 한다
  (MySQL·PostgreSQL·DynamoDB → `db`, Redis → `cache`, Kafka·RabbitMQ → `message-queue`).
- 새 글은 아래 목록에서 먼저 고른다. 맞는 것이 없을 때만 새 태그를 만들고 이 목록에 추가한다.

| 태그 | 묶는 주제 |
| --- | --- |
| `db` | RDB·NoSQL 전반, 인덱스, 디스크 I/O, PK 전략 |
| `cache` | Redis, 캐시 전략·장애 |
| `transaction` | 트랜잭션 경계, 전파 |
| `aop` | 프록시 패턴, 프록시 팩토리, AOP |
| `auth` | 인증·인가, 자격 증명 관리 (Spring Security, IAM) |
| `web` | 쿠키, CSRF 등 브라우저·HTTP 동작 |
| `cryptography` | 대칭키·비대칭키, 전자 서명 |
| `message-queue` | 메시지 브로커 |
| `ci-cd` | 빌드·배포 파이프라인 |
| `iac` | 인프라 코드화 (Terraform) |
| `monitoring` | 메트릭 수집, 대시보드 |
| `aws` | AWS 서비스 운영 |
| `ai` | AI 활용 경험, 개발자의 역할 |

## Chirpy 주의사항

- `description`이 비면 본문 앞부분이 meta description/목록 요약으로 쓰인다.
  본문에 HTML 주석(`<!-- -->`)을 두면 그 내용이 요약에 새어 나오므로 본문에 주석을 남기지 않는다.
- 카테고리는 최대 2단계 `[상위, 하위]`, 태그는 소문자. 철자·대소문자가 다르면 별개로 묶인다.
- 존재하지 않는 로컬 이미지 경로를 쓰면 htmlproofer가 실패해 배포가 막힌다.
- 아바타(`assets/img/avatar.jpg`)는 112×112로 늘려 그리므로(`object-fit` 없음) 반드시 정사각형이어야 한다.
- 이 파일(CLAUDE.md)은 `_config.yml`의 `exclude`에 있어 사이트에 올라가지 않는다.
- kramdown `hard_wrap: true`라 엔터 한 번이 줄바꿈(`<br>`)이 된다 (velog·Obsidian과 동일).
  본문 타이포그래피(velog 값)는 `assets/css/jekyll-theme-chirpy.scss`에 있다.
- 로컬 검증 빌드는 `--disable-disk-cache`를 붙인다. 사용자가 띄워 둔 `jekyll s`가
  옛 설정으로 `.jekyll-cache`를 덮어써 결과가 틀어질 수 있다 (CI는 캐시를 쓰지 않음).

## 검색 노출 (SEO)

- `description`: 검색 결과 요약, 구조화 데이터, RSS에 쓰인다. **블로그 화면(글 제목 아래, 홈 목록, 관련 글)에서는 CSS로 숨긴다** (사용자 요청).
  비우면 본문 첫 줄이 대신 나가는데, 소제목(`들어가며`, `개요`)만 나가는 경우가 많다.
  글의 핵심(무슨 문제였고 결론이 무엇인지)을 앞 문장에 두고, 글 본문의 말투를 따른다.
- 작성자: `_config.yml`의 `author`가 구조화 데이터(JSON-LD)의 `author`로 나간다.
- 수정일: `_plugins/posts-lastmod-hook.rb`가 git 이력에서 **본문이 바뀐 커밋만** 수정으로 센다.
  front matter(태그, description)만 바꾼 커밋은 수정일을 바꾸지 않는다.
  본문 문법만 고친 커밋도 수정으로 잡히므로, 수정일을 직접 정하려면 front matter에 `last_modified_at`을 적는다.
- 이미지 크기: `_plugins/image-dimensions.rb`가 본문 PNG에 `width`/`height`를 자동으로 넣는다
  (이미지가 늦게 뜰 때 본문이 밀리는 것을 막는다). 본문에 크기를 따로 적지 않아도 된다.
- 검색 도구: Google Search Console, Bing Webmaster Tools, Naver 서치어드바이저에 등록한다 (Bing·Naver는 2026-12-18).
  셋 다 HTML 태그 인증이라 `_config.yml`의 `webmaster_verifications` 값을 지우면 인증이 풀린다.
  Naver 태그는 jekyll-seo-tag가 지원하지 않아 `_includes/metadata-hook.html`이 출력한다.
  Claude 크롬 확장은 네이버 사이트에 접근하지 못하므로, 서치어드바이저 화면 조작(소유확인, 사이트맵 제출)은 사용자가 직접 한다.
- 네이버 서치어드바이저에는 `sitemap.xml`과 `/rss.xml`을 제출해 두었다 (2026-12-18).
  `/rss.xml`은 저장소 루트의 `rss.xml`이 만드는 RSS 2.0 피드로, 항목 요약에 글의 `description`을 쓴다.
  테마가 만드는 `/feed.xml`(Atom)은 네이버 RSS 제출에서 "사이트맵/RSS 형식이 올바르지 않습니다"로 거부되므로 `rss.xml`을 지우지 않는다.
- HTTPS 강제(Settings → Pages의 Enforce HTTPS)는 켜져 있다.

## 남은 작업

- velog 글 이전: velog 이미지 URL은 내려받아 `assets/img/posts/<슬러그>/`로 옮긴다
