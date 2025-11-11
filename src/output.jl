using Images, FileIO, IOBuffer

abstract type Output end

struct ErrorOutput <: Output
    err::Exception
end
render(o::ErrorOutput) = efus"""
Label text=(
  io = IOBuffer();
  Base.showerror(io, o.err);
  String(take!(io))
) wrap=true selectable=true
"""


struct PlainOutput <: Output
    value::Any
end
render(o::PlainOutput) = efus"""
Label text=(string(o.value)) selectable=true wrap=true
"""

struct ImageOutput <: Output
    data::Vector{UInt8}
end
render(o::ImageOutput) = efus"Image resource=(o.data)"

struct NoOutput <: Output end
render(::NoOutput) = efus"Separator"

OutputView(; output::Output) = render(output)

function getoutput(m::Module, c)
    return try
        value = Core.eval(m, Meta.parse(c))
        if value isa AbstractArray{<:Colorant}
            io = IOBuffer()
            save(Stream(format"PNG", io), value)
            ImageOutput(take!(io))
        else
            PlainOutput(value)
        end
    catch e
        ErrorOutput(e)
    end
end
