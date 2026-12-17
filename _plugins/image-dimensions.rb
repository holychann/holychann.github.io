# frozen_string_literal: true
#
# 본문 이미지에 width/height 속성을 자동으로 넣는다.
#
# 크기 속성이 없으면 브라우저가 이미지를 받기 전까지 자리를 잡아 두지 못해,
# 이미지가 뜨는 순간 아래 내용이 밀린다(레이아웃 이동, CLS).
# 글 본문에 크기를 일일이 적지 않도록 빌드할 때 파일에서 읽어 채운다.
#
# - 저장소 안의 PNG만 처리한다 (`/assets/...`로 시작하는 경로).
# - height가 이미 있으면 건드리지 않는다.
# - width="420"처럼 숫자 너비가 있으면 그 비율에 맞춘 height만 넣는다.
# - width="70%"처럼 숫자가 아닌 너비면 height 대신 style="aspect-ratio: 가로/세로"를 넣는다
#   (style 속성이 이미 있으면 건드리지 않는다).

module ImageDimensions
  IMG_TAG = /<img\b[^>]*>/m
  PNG_SIGNATURE = "\x89PNG\r\n\x1A\n".b

  class << self
    def add_to(html, source)
      html.gsub(IMG_TAG) do |tag|
        attrs = size_attrs(tag, source)
        attrs ? tag.sub(%r{\s*/?>\z}) { |close| "#{attrs}#{close}" } : tag
      end
    end

    private

    def size_attrs(tag, source)
      return if tag.match?(/\sheight=/i)

      src = tag[/\ssrc="([^"]+)"/i, 1]
      return unless src&.start_with?("/") && !src.start_with?("//")

      width, height = png_size(File.join(source, src.sub(/[?#].*\z/, "")))
      return unless width && height

      given = tag[/\swidth="([^"]*)"/i, 1]
      if given.nil?
        %( width="#{width}" height="#{height}")
      elsif given.match?(/\A\d+\z/)
        %( height="#{(height * given.to_f / width).round}")
      elsif !tag.match?(/\sstyle=/i)
        # 테마가 `<img ... />`의 " /"를 지우면서 속성 안의 " /"까지 지우므로 공백 없이 쓴다.
        %( style="aspect-ratio: #{width}/#{height};")
      end
    end

    # PNG는 파일 앞 24바이트(시그니처 + IHDR)에 가로·세로 크기가 들어 있다.
    def png_size(path)
      return unless File.file?(path)

      header = File.binread(path, 24)
      return unless header&.bytesize == 24 && header.start_with?(PNG_SIGNATURE)

      width, height = header.byteslice(16, 8).unpack("N2")
      [width, height] if width.positive? && height.positive?
    end
  end
end

Jekyll::Hooks.register :documents, :post_convert do |doc|
  next unless doc.output_ext == ".html" && doc.content.include?("<img")

  doc.content = ImageDimensions.add_to(doc.content, doc.site.source)
end
