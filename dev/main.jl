using Revise
using Nb
using Gtak

app = Nb.createapplication()

errormonitor(
    @async Revise.entr(
        [], [Nb]; postpone = true
    ) do
        println("Reloading...")
        schedule(app) do
            @time Gtak.reload!(app; all = true)
        end
    end
)

app |> run
