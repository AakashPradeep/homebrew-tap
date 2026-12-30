class Mdread < Formula
  desc "Zero-server offline Markdown and Mermaid reader"
  homepage "https://github.com/AakashPradeep/mdread"
  url "https://github.com/AakashPradeep/mdread/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "5032c6326cad5220b3d71e661f761c7e9e4848ef11e55b175c2e4a72e4aaa81a"
  license "Apache-2.0"
  revision 1

  depends_on "python@3.12"

  def install
    libexec.install "mdread.py", "reader.html", "reader.js", "reader.css",
                    "README.md", "LICENSE", "NOTICE", "vendor"

    (bin/"mdread").write <<~EOS
      #!/bin/bash
      exec "#{Formula["python@3.12"].opt_bin}/python3.12" "#{libexec}/mdread.py" "$@"
    EOS
  end

  def post_install
    %w[README.md LICENSE NOTICE].each do |file|
      if (prefix/file).exist? && !(libexec/file).exist?
        ln_s prefix/file, libexec/file
      end
    end
  end

  test do
    assert_path_exists libexec/"LICENSE"
    assert_path_exists libexec/"NOTICE"
    assert_path_exists libexec/"README.md"
    (testpath/"sample.md").write "# Homebrew test\n\nOffline Markdown works.\n"
    system bin/"mdread", testpath/"sample.md",
           "--output", testpath/"sample.html", "--no-open"
    assert_path_exists testpath/"sample.html"
    assert_match "Homebrew test", (testpath/"sample.html").read
  end
end
