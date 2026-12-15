local Match3FiniteSequenceDemoLevel = {
  schemaVersion = 2,
  id = "FiniteSequenceDemo",
  name = "\230\156\137\233\153\144\231\148\159\228\186\167\239\188\154\232\191\158\231\187\173\233\135\141\229\164\141\239\188\143\232\128\151\229\176\189\239\188\143\230\153\174\233\128\154\232\161\165\230\163\139",
  rows = 5,
  cols = 5,
  moves = 30,
  seed = 20261023,
  cells = {},
  goals = {
    {
      kind = "AnimalCollect",
      color = 6,
      count = 30
    }
  },
  items = {Hammer = 40, Shuffle = 3},
  itemSlots = {"Hammer", "Shuffle"},
  stars = {
    100,
    500,
    1500
  },
  producers = {
    ["1,5"] = {
      queuePolicy = "FiniteSequenceV1",
      cycleTimes = 1,
      queue = {
        {
          entity = {type = "Animal", color = 5},
          repeatCount = 2
        },
        {
          entity = {type = "Animal", color = 3}
        }
      }
    }
  },
  source = {
    kind = "syntheticWithSourceQueue",
    adaptations = {
      "\229\143\170\229\128\159\231\148\168166\229\133\179(1,5)\230\153\174\233\128\154\232\137\178\230\156\137\233\153\144\229\137\141\231\188\128\239\188\155\229\136\157\231\155\152\228\184\141\230\182\136\232\128\151\228\184\186\233\161\185\231\155\174\231\186\166\229\174\154\239\188\140\229\133\182\228\187\150\229\184\131\229\177\128/\231\155\174\230\160\135/\231\167\141\229\173\144/\229\186\147\229\173\152\228\184\186\230\138\128\230\156\175\230\160\183\228\190\139\227\128\130"
    }
  }
}
for RowIndex = 1, 5 do
  for ColumnIndex = 1, 5 do
    Match3FiniteSequenceDemoLevel.cells[(RowIndex - 1) * 5 + ColumnIndex] = {
      content = {
        type = "Animal",
        color = (RowIndex + ColumnIndex) % 6 + 1
      }
    }
  end
end
Match3FiniteSequenceDemoLevel.cells[1].content.color = 1
Match3FiniteSequenceDemoLevel.cells[2].content.color = 2
Match3FiniteSequenceDemoLevel.cells[3].content.color = 1
Match3FiniteSequenceDemoLevel.cells[7].content.color = 1
return Match3FiniteSequenceDemoLevel
