require "yaml"
require "cgi"
require "date"

data = YAML.safe_load(File.read(File.join(__dir__, "../_data/research.yml")))
today = Time.now.getlocal("+09:00").to_date

def tex(text)
  special = { "\\" => "\\textbackslash{}", "~" => "\\textasciitilde{}", "^" => "\\textasciicircum{}" }
  text.gsub(/[\\{}&%$#_~^]/) { |c| special.fetch(c) { "\\#{c}" } }
end

puts "\\section*{Research Interests}", tex(data.fetch("interests"))
{"working_papers" => "Working Papers", "works_in_progress" => "Selected Work in Progress"}.each do |key, heading|
  next if data.fetch(key).empty?
  puts "\\section*{#{heading}}", "\\begin{itemize}"
  data[key].each do |paper|
    line = "\\item \\textit{#{tex(paper.fetch('title'))}}"
    line << " (#{tex(paper['title_note'])})" if paper["title_note"]
    authors = CGI.unescapeHTML(paper.fetch("coauthors_html", "").gsub(/<[^>]+>/, ""))
    line << ", #{tex(authors)}" unless authors.empty?
    puts line
    puts "\\begin{itemize}\\item #{tex(paper['note'])}\\end{itemize}" if paper["note"]
  end
  puts "\\end{itemize}"
end

{"seminar" => "Invited Seminars", "conference" => "Conference Presentations"}.each do |type, heading|
  talks = data.fetch("presentations").select { |t| t.fetch("type", "conference") == type }
  next if talks.empty?
  puts "\\section*{#{heading}}", "\\begin{itemize}"
  talks.group_by { |t| t["year"] || Date.iso8601(t.fetch("date")).year }.sort.each do |year, entries|
    venues = entries.sort_by { |t| t.fetch("date", "") }.map do |t|
      scheduled = t["date"] && Date.iso8601(t["date"]) > today
      tex(t.fetch("venue")) + (scheduled ? " (scheduled)" : "")
    end
    puts "\\item #{year}: #{venues.join(', ')}"
  end
  puts "\\end{itemize}"
end
