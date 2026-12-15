using Documenter, RegressionAndOtherStories

makedocs(
    modules = [RegressionAndOtherStories],
    format = Documenter.HTML(; prettyurls = get(ENV, "CI", nothing) == "true"),
    authors = "Rob J Goedman",
    sitename = "RegressionAndOtherStories.jl",
    pages = ["Home" => "index.md"],
    checkdocs = :exports,
)

deploydocs(
    repo = "github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl.git",
    push_preview = true,
)
