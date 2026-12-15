local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ActionEffectPresentation = {}
Match3ActionEffectPresentation.SupportedBindings = {
  item = {
    Shuffle = true,
    ForceSwap = true,
    Wand = true
  },
  combo = {BirdLine = true, BirdBomb = true},
  entity = {
    Roost = true,
    BigEyeMonster = true,
    Venom = true,
    Octopus = true,
    HoneyBottle = true
  }
}

function Match3ActionEffectPresentation.BuildCells(Record)
  local Cells = {}
  local SeenCells = {}
  if Record.Kind == "entityFeedback" and Record.Details.FeedbackKind == "Spawn" and Record.Details.BindingId then
    if not Record.Details.SourceEntityId then
      return Match3Failure.Reject("\230\156\137\230\157\165\230\186\144\231\187\145\229\174\154\231\154\132\229\135\186\231\148\159\229\143\141\233\166\136\231\188\186\229\176\145\231\156\159\229\174\158\230\157\165\230\186\144\232\186\171\228\187\189")
    end
    local State = Record.Details.State
    if not State then
      return Match3Failure.Reject("\230\156\137\230\157\165\230\186\144\231\154\132\229\135\186\231\148\159\229\143\141\233\166\136\231\188\186\229\176\145\231\156\159\229\174\158\231\155\174\230\160\135\229\167\191\230\128\129")
    end
    Cells[1] = {
      r = State.Row,
      c = State.Column
    }
    return Cells
  end
  if Record.Kind ~= "transform" and Record.Kind ~= "swap" and Record.Kind ~= "shuffle" then
    return Cells
  end
  for _, Change in ipairs(Record.Changes or {}) do
    for _, State in ipairs({
      Change.Before,
      Change.After
    }) do
      if State then
        local CellKey = State.Row .. "," .. State.Column
        if not SeenCells[CellKey] then
          SeenCells[CellKey] = true
          Cells[#Cells + 1] = {
            r = State.Row,
            c = State.Column
          }
        end
      end
    end
  end
  return Cells
end

return Match3Failure.Expose(Match3ActionEffectPresentation)
