local Shared = {}
local Util = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayUtil")
Shared.INFO_COLUMNS = 2
Shared.INFO_CELL_HEIGHT = 96
Shared.FILTER_BUTTON_MIN_WIDTH = 200
Shared.FILTER_BUTTON_HEIGHT = 58
Shared.ACTION_BUTTON_WIDTH = 200
Shared.SEARCH_CLEAR_WIDTH = 120
Shared.FILTER_MENU_MAX_HEIGHT = 280
Shared.FILTER_OPTION_MIN_WIDTH = 200
Shared.FILTER_OPTION_ROW_BUDGET = 1200
Shared.BUTTON_FONT_SIZE = 28
Shared.BUTTON_PADDING = 56
Shared.PREPARE_STATE_IDLE = Util.PREPARE_STATE_IDLE
Shared.PREPARE_STATE_PREPARING = Util.PREPARE_STATE_PREPARING
Shared.PREPARE_STATE_READY = Util.PREPARE_STATE_READY
Shared.HasValidPos = Util.HasValidPos
Shared.GetEntryKey = Util.GetEntryKey
Shared.FormatEntryLog = Util.FormatEntryLog
Shared.GetScenarioSys = Util.GetScenarioSys
Shared.COLOR_TAB_NORMAL = {
  0.16,
  0.18,
  0.22,
  1
}
Shared.COLOR_TAB_SELECTED = {
  0.12,
  0.42,
  0.82,
  1
}
Shared.COLOR_ENTRY_NORMAL = {
  0.14,
  0.16,
  0.2,
  1
}
Shared.COLOR_ENTRY_SELECTED = {
  0.86,
  0.52,
  0.1,
  1
}
Shared.COLOR_ACTION_NORMAL = {
  0.18,
  0.38,
  0.28,
  1
}
Shared.COLOR_ACTION_PREPARING = {
  0.72,
  0.48,
  0.1,
  1
}
Shared.COLOR_ACTION_READY = {
  0.16,
  0.58,
  0.3,
  1
}
Shared.COLOR_ACTION_DISABLED = {
  0.22,
  0.22,
  0.24,
  0.85
}
Shared.COLOR_POI_RISK = {
  0.95,
  0.22,
  0.18,
  1
}
Shared.PLAY_TYPE_ORDER = {
  A = 1,
  B = 2,
  C = 3,
  D = 4,
  F = 5,
  E1 = 6,
  G = 7
}
Shared.UNGROUPED_LABEL = "\230\156\170\229\136\134\231\187\132"
Shared.NONE_TYPE_ID = 0
Shared.UNKNOWN_TYPE_LABEL = "\230\156\170\231\159\165\231\177\187\229\158\139"
Shared.CHAPTER_TYPE_BASE = -10000
Shared.CHAPTER_UNGROUPED_TYPE_ID = -19999
Shared.STORY_CHAPTER_MAX = 2
Shared.HYDRATE_BATCH = 8

function Shared.GetDebugPanelClass()
  return require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel")
end

function Shared.GetCatalog()
  return require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayCatalog")
end

function Shared.GetPlayData()
  return Shared.GetCatalog().GetEntries()
end

function Shared.GetUIManager()
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if not SystemManager then
    return nil
  end
  return SystemManager:GetGameSystem(UE.USPGameUIManager.StaticClass())
end

function Shared.MakeMargin(Left, Top, Right, Bottom)
  local Padding = UE.FMargin()
  Padding.Left = Left or 0
  Padding.Top = Top or 0
  Padding.Right = Right or 0
  Padding.Bottom = Bottom or 0
  return Padding
end

function Shared.MakeLinearColor(Color)
  local Values = Color or {
    1,
    1,
    1,
    1
  }
  return UE.FLinearColor(Values[1] or 1, Values[2] or 1, Values[3] or 1, Values[4] or 1)
end

function Shared.MakeSlateColor(Color)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = Shared.MakeLinearColor(Color)
  return SlateColor
end

function Shared.SetButtonColor(Button, Color)
  if nil == Button or nil == Color then
    return
  end
  if Button.SetBackgroundColor then
    Button:SetBackgroundColor(Shared.MakeLinearColor(Color))
  end
end

function Shared.SetButtonEnabled(Button, bEnabled)
  if nil == Button then
    return
  end
  if Button.SetIsEnabled then
    Button:SetIsEnabled(bEnabled and true or false)
  end
end

function Shared.AddChild(Parent, Child, Padding)
  if nil == Parent or nil == Child then
    return nil
  end
  local Slot
  if Parent.AddChild then
    Slot = Parent:AddChild(Child)
  elseif Parent.SetContent then
    Parent:SetContent(Child)
    Slot = Child.Slot
  end
  if Slot and Padding then
    Slot:SetPadding(Padding)
  end
  return Slot
end

function Shared.SetFill(Slot)
  if nil == Slot or nil == Slot.SetSize then
    return
  end
  Slot:SetSize(UE.FSlateChildSize(UE.ESlateSizeRule.Fill))
end

function Shared.SortedKeys(Map)
  local Keys = {}
  for Key in pairs(Map) do
    Keys[#Keys + 1] = Key
  end
  table.sort(Keys, function(Left, Right)
    if type(Left) == "number" and type(Right) == "number" then
      return Left < Right
    end
    return tostring(Left) < tostring(Right)
  end)
  return Keys
end

function Shared.FormatActLabel(Act)
  if nil == Act or Act == Shared.UNGROUPED_LABEL then
    return Shared.UNGROUPED_LABEL
  end
  if 0 == Act then
    return "\229\186\143\231\171\160"
  end
  return string.format("\231\172\172%d\229\185\149", Act)
end

function Shared.FormatSecLabel(Section)
  if nil == Section or Section == Shared.UNGROUPED_LABEL then
    return Shared.UNGROUPED_LABEL
  end
  return string.format("\231\172\172%d\232\138\130", Section)
end

function Shared.ParseLeadingNumber(Text)
  return tonumber(string.match(tostring(Text or ""), "(%d+)"))
end

function Shared.TrimSearchText(Text)
  Text = tostring(Text or "")
  Text = string.gsub(Text, "^%s+", "")
  Text = string.gsub(Text, "%s+$", "")
  return Text
end

function Shared.TextContains(Haystack, Needle)
  Haystack = tostring(Haystack or "")
  Needle = tostring(Needle or "")
  if "" == Needle then
    return true
  end
  if string.find(Haystack, Needle, 1, true) then
    return true
  end
  return string.find(string.lower(Haystack), string.lower(Needle), 1, true) ~= nil
end

function Shared.EntryMatchesSearch(Entry, Keyword)
  if nil == Entry then
    return false
  end
  Keyword = Shared.TrimSearchText(Keyword)
  if "" == Keyword then
    return true
  end
  if Shared.TextContains(Entry.Id, Keyword) then
    return true
  end
  if Shared.TextContains(Entry.Name, Keyword) then
    return true
  end
  if Shared.TextContains(Entry.Chapter, Keyword) then
    return true
  end
  if Shared.TextContains(Entry.TaskType, Keyword) then
    return true
  end
  if nil ~= Entry.Act and Shared.TextContains(Shared.FormatActLabel(Entry.Act), Keyword) then
    return true
  end
  if nil ~= Entry.Section and Shared.TextContains(Shared.FormatSecLabel(Entry.Section), Keyword) then
    return true
  end
  return false
end

function Shared.CountChars(Text)
  local Count = 0
  local Index = 1
  local Source = tostring(Text or "")
  while Index <= #Source do
    local Byte = string.byte(Source, Index)
    if Byte < 128 then
      Index = Index + 1
    elseif Byte < 224 then
      Index = Index + 2
    elseif Byte < 240 then
      Index = Index + 3
    else
      Index = Index + 4
    end
    Count = Count + 1
  end
  return Count
end

function Shared.GetAdaptiveWidth(Text, MinWidth)
  local Width = math.floor(Shared.CountChars(Text) * 32 + Shared.BUTTON_PADDING)
  return math.max(MinWidth or Shared.FILTER_BUTTON_MIN_WIDTH, Width)
end

function Shared.EnableTextWrap(TextWidget, bWrap)
  if nil == TextWidget then
    return
  end
  if TextWidget.SetAutoWrapText then
    pcall(TextWidget.SetAutoWrapText, TextWidget, bWrap and true or false)
  elseif nil ~= TextWidget.AutoWrapText then
    TextWidget.AutoWrapText = bWrap and true or false
  end
end

return Shared
