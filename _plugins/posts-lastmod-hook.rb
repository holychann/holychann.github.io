#!/usr/bin/env ruby
#
# 글의 수정일(last_modified_at)을 git 이력에서 구한다.
#
# 본문이 바뀐 커밋만 수정으로 본다. front matter(태그, description 등)만 바뀐 커밋은 건너뛴다.
# 그러지 않으면 태그를 한꺼번에 고친 날이 모든 글의 수정일이 되어, 검색엔진에 주는
# dateModified와 사이트맵 lastmod가 실제와 달라진다.
#
# 글의 front matter에 last_modified_at을 직접 적으면 그 값이 이긴다
# (이 훅은 파일을 읽기 전에 돌고, front matter가 나중에 덮어쓴다).

require "open3"

module PostsLastmod
  FRONT_MATTER = /\A---\s*\n.*?\n---\s*\n/m

  @head = nil
  @dates = {}

  class << self
    # HEAD가 바뀌었을 때만 캐시를 비운다. `jekyll s`가 저장할 때마다 git을 다시 돌리지 않게 한다.
    def sync(source)
      head = git(source, "rev-parse", "HEAD")
      return if head == @head

      @head = head
      @dates = {}
    end

    def date_for(source, path)
      @dates[path] = find(source, path) unless @dates.key?(path)
      @dates[path]
    end

    private

    # 최신 커밋부터 바로 앞 커밋과 본문을 비교해, 본문이 달라진 첫 커밋의 날짜를 돌려준다.
    # 글을 처음 추가한 커밋까지 본문이 같으면 수정된 적이 없으므로 nil.
    # git이 내용을 읽지 못하면 틀린 날짜를 내느니 수정일을 비워 둔다.
    def find(source, path)
      log = git(source, "log", "--format=%H\t%ad", "--date=iso", "--", path)
      commits = log.to_s.lines.map { |line| line.chomp.split("\t", 2) }
      bodies = Hash.new { |cache, sha| cache[sha] = body(source, sha, path) }

      commits.each_cons(2) do |(sha, date), (older_sha, _)|
        newer = bodies[sha]
        older = bodies[older_sha]
        return nil if newer.nil? || older.nil?
        return date.force_encoding("UTF-8") if newer != older
      end
      nil
    end

    def body(source, sha, path)
      git(source, "show", "#{sha}:./#{path}")&.sub(FRONT_MATTER, "")&.strip
    end

    # 로케일과 무관하게 바이트로 읽는다 (한글 본문을 ASCII 로케일에서 읽어도 깨지지 않게).
    def git(source, *args)
      out, status = Open3.capture2("git", *args, chdir: source, err: File::NULL, binmode: true)
      status.success? ? out.strip : nil
    rescue SystemCallError
      nil
    end
  end
end

Jekyll::Hooks.register :site, :after_reset do |site|
  PostsLastmod.sync(site.source)
end

Jekyll::Hooks.register :posts, :post_init do |post|
  date = PostsLastmod.date_for(post.site.source, post.relative_path)
  post.data["last_modified_at"] = date if date
end
