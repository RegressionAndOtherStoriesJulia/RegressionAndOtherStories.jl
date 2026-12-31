using Documenter, RegressionAndOtherStories
using RegressionAndOtherStories: StatBookSuiteTools

# Load the packages that activate StatBookSuiteTools.jl's extensions, so the
# docstrings of the extension methods are included as well.
using CmdStan, DynamicHMC, Turing, MCMCChains, CairoMakie

makedocs(
    modules = [RegressionAndOtherStories; StatBookSuiteTools; [Base.get_extension(StatBookSuiteTools, e)
        for e in (:CmdStanExt, :DynamicHMCExt, :TuringExt, :MakieExt)]],
    # The functions of StatBookSuiteTools.jl that the notebooks don't use are not listed
    checkdocs_ignored_modules = [StatBookSuiteTools],
    doctest = false,   # StatBookSuiteTools.jl runs the doctests of its functions
    format = Documenter.HTML(; prettyurls = haskey(ENV, "GITHUB_ACTIONS"), edit_link = "main"),
    authors = "Rob J Goedman and contributors.",
    sitename = "RegressionAndOtherStories.jl",
    repo = Remotes.GitHub("RegressionAndOtherStoriesJulia", "RegressionAndOtherStories.jl"),
    pages = [
        "Home" => "index.md",
        "Using a sampler" => "samplers.md",
        "Results per chapter" => "results.md",
        "Timings of the samplers" => "timings.md",
        "Open items per chapter" => "open_items.md",
        "Testing the notebooks" => "testing.md",
        "Suite notes" => "suite_notes.md",
        "Acknowledgements" => "acknowledgements.md",
        "References" => "references.md",
        "Functions" => "functions.md",
    ],
    checkdocs = :exports,
)

deploydocs(
    repo = "github.com/RegressionAndOtherStoriesJulia/RegressionAndOtherStories.jl.git",
    devbranch = "main",
    push_preview = true,
)
