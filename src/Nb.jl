module Nb
using Gtak
using Gtak: Notebook as GtakNotebook
using JSON3

include("./output.jl")

@kwdef mutable struct Cell
    id::UInt
    content::Reactant{String} = Reactant("")
    output::Reactant{UInt} = Reactant{UInt}(0x00)
    running::Reactant{Bool} = Reactant(false)
end
Base.@kwdef struct Notebook
    cells::Reactant{Vector{Cell}} = Reactant(Cell[])
    mod::Module = Module(gensym())
    outputs::Dict{UInt,Output} = Dict{UInt,Output}()
    outsm::Base.Semaphore = Base.Semaphore(1)
end
@ionic function Base.write(p::String, nb::Notebook)
    return open(p, "w") do f
        JSON3.write(
            f,
            Dict(:cells => [Dict(:id => c.id, :content => c.content') for c in nb.cells']),
        )
    end
end

function Base.read!(nb::Notebook, p::String)
    data = open(JSON3.read, p)
    return alter!(nb.cells) do cells
        for cell in data[:cells]
            push!(
                cells,
                Cell(id = UInt(cell[:id]), content = Reactant{String}(cell[:content])),
            )
        end
    end
end
function notebook()
    nb = Notebook()
    Core.eval(nb.mod, quote
        const OUT = $(nb.outputs)
    end)
    return nb
end
@ionic function run!(nb::Notebook, c::Cell)
    c.running' && return
    index = Base.acquire(nb.outsm) do
        idx = isempty(nb.outputs) ? one(UInt) : maximum(keys(nb.outputs)) + one(UInt)
        nb.outputs[idx] = NoOutput()
        idx
    end
    c.running' = true
    nb.outputs[index] = getoutput(nb.mod, c.content')
    c.output' = index
    c.running' = false
    return
end


function addcell!(nb::Notebook, content::String = "")
    return alter!(nb.cells) do cells
        id = isempty(cells) ? one(UInt) : maximum(c -> c.id, cells) + one(UInt)
        cell = Cell(; id, content = Reactant(content))
        push!(cells, cell)
        cell
    end
end
@kwdef mutable struct EditorTab
    notebook::Notebook = notebook()
    path::Reactant = Reactant{Union{String,Nothing}}(nothing)
end

@kwdef struct Editor
    tabs::Reactant{Vector{EditorTab}} = Reactant{Vector{EditorTab}}(EditorTab[])
    ctab::Reactant{Union{Nothing,EditorTab}} = Reactant{Union{Nothing,EditorTab}}(nothing)
end


include("./editor.jl")

include("./nb.jl")
include("./app.jl")

end
