local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Failure = require(Match3ModulePath .. "Core/Match3Failure")
local Match3LevelBrowser = require(Match3ModulePath .. "Diagnostics/Match3LevelBrowser")
local Match3LevelBrowserPanel = {}
local RowColor = {
  registered = {
    0.1,
    0.15,
    0.24,
    0.92
  },
  experimental = {
    0.17,
    0.13,
    0.08,
    0.92
  },
  diagnostic = {
    0.12,
    0.12,
    0.13,
    0.9
  },
  evidence = {
    0.55,
    0.85,
    0.58,
    1.0
  },
  pending = {
    0.85,
    0.7,
    0.36,
    1.0
  }
}
local MaxDetailBytes = 72

function Match3LevelBrowserPanel.RequiredWidgets()
  local Names = {
    "LevelBrowserOverlay",
    "Editable_LevelQuery",
    "Text_LevelBrowserSummary",
    "Text_LevelBrowserStatus",
    "Text_LevelEmpty",
    "Label_LevelFilter",
    "Label_LevelGo",
    "Label_LevelClose",
    "Button_LevelFilter",
    "Button_LevelGo",
    "Button_LevelClose",
    "UniFallView_Levels"
  }
  return Names
end

function Match3LevelBrowserPanel.New(Controller, Entries)
  local Panel = setmetatable({
    Controller = Controller,
    Browser = Match3LevelBrowser.New(Entries),
    Ready = false,
    EntryHandles = {},
    EntryIndex = {}
  }, {__index = Match3LevelBrowserPanel})
  return Panel
end

local function Shorten(Text)
  if type(Text) ~= "string" then
    return ""
  end
  local Single = Text:gsub("%s+", " ")
  if #Single <= MaxDetailBytes then
    return Single
  end
  return Single:sub(1, MaxDetailBytes) .. "\226\128\166"
end

local function Tint(Widget, Components)
  if not Widget then
    return
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = UE.FLinearColor(Components[1], Components[2], Components[3], Components[4])
  Widget:SetColorAndOpacity(SlateColor)
end

local function Paint(Widget, Components)
  if not Widget then
    return
  end
  Widget:SetBackgroundColor(UE.FLinearColor(Components[1], Components[2], Components[3], Components[4]))
end

function Match3LevelBrowserPanel:Hide()
  if self.Controller.WidgetBP.LevelBrowserOverlay then
    self.Controller:_Visible("LevelBrowserOverlay", false)
  end
  self.VisibleRows = nil
end

function Match3LevelBrowserPanel:BindEntryClick(EntryWidget, Index)
  if not EntryWidget or not EntryWidget.RowRoot then
    return
  end
  self.EntryIndex[EntryWidget] = Index
  if self.EntryHandles[EntryWidget] then
    return
  end
  local Controller, DelegateGeneration = self.Controller, self.Controller.DelegateGeneration
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.RowRoot.OnClicked, Controller, function(Owner, DelegateID)
    if not Owner.bActive or DelegateGeneration ~= Owner.DelegateGeneration or Owner.Dialog ~= "levels" then
      return
    end
    local Current = self.EntryIndex[EntryWidget]
    if Current then
      self:SelectIndex(Current)
    end
  end)
  if Handle then
    self.EntryHandles[EntryWidget] = Handle
    Controller.DelegateHandles[#Controller.DelegateHandles + 1] = Handle
  end
end

function Match3LevelBrowserPanel:Bind()
  local Controller, Missing = self.Controller, {}
  if self.Ready and self.BoundGeneration == Controller.DelegateGeneration then
    return true
  end
  self.Ready = false
  for _, Name in ipairs(self.RequiredWidgets()) do
    if not Controller.WidgetBP[Name] then
      Missing[#Missing + 1] = Name
    end
  end
  if #Missing > 0 then
    self.AssetReason = "\229\133\179\229\141\161\230\181\143\232\167\136\230\142\167\228\187\182\229\176\154\230\156\170\228\186\164\228\187\152\239\188\154" .. table.concat(Missing, ",")
    self:Hide()
    return false, self.AssetReason
  end
  self.Ready, self.AssetReason = true, nil
  self.BoundGeneration = Controller.DelegateGeneration
  Controller:_Button("LevelFilter", function()
    if Controller.Dialog ~= "levels" then
      return
    end
    self.Browser:NextFilter()
    self:Refresh()
  end)
  Controller:_Button("LevelClose", function()
    if Controller.Dialog == "levels" then
      Controller:_CloseDialog()
    end
  end)
  Controller:_Button("LevelGo", function()
    self:Goto(tostring(Controller.WidgetBP.Editable_LevelQuery:GetText()))
  end)
  local DelegateGeneration = Controller.DelegateGeneration
  Controller.DelegateHandles[#Controller.DelegateHandles + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Controller.WidgetBP.Editable_LevelQuery.OnTextChanged, Controller, function(Owner, DelegateID, Text)
    if not Owner.bActive or DelegateGeneration ~= Owner.DelegateGeneration or Owner.Dialog ~= "levels" then
      return
    end
    local bChanged, Reason = self.Browser:SetQuery(tostring(Text))
    if bChanged then
      self:Refresh()
    else
      Owner:_Text("Text_LevelBrowserStatus", Reason)
    end
  end)
  local LevelList = Controller.WidgetBP.UniFallView_Levels
  Controller.DelegateHandles[#Controller.DelegateHandles + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(LevelList.BP_OnEntryInitialized, Controller, function(Owner, DelegateID, EntryIndex, EntryWidget)
    if not Owner.bActive or DelegateGeneration ~= Owner.DelegateGeneration or Owner.Dialog ~= "levels" then
      return
    end
    self:FillEntry((tonumber(EntryIndex) or 0) + 1, EntryWidget)
  end)
  Controller.DelegateHandles[#Controller.DelegateHandles + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(LevelList.BP_OnItemClicked, Controller, function(Owner, DelegateID, ItemIndex)
    if not Owner.bActive or DelegateGeneration ~= Owner.DelegateGeneration or Owner.Dialog ~= "levels" then
      return
    end
    self:SelectIndex((tonumber(ItemIndex) or 0) + 1)
  end)
  self:Hide()
  return true
end

function Match3LevelBrowserPanel:Open()
  local Controller = self.Controller
  if not (self.Ready and Controller.bActive) or Controller.Dialog or Controller.Native and (Controller.Native.bCancelled or Controller.Native.bPlaying) then
    return false
  end
  Controller.bAutoReplay = false
  Controller:_Dialog("levels", "\233\128\137\230\139\169\229\133\179\229\141\161\228\188\154\233\135\141\229\187\186\229\189\147\229\137\141\228\188\154\232\175\157\239\188\155\229\174\158\233\170\140\229\133\179\228\184\141\232\174\161\229\142\159\229\133\179\233\128\154\229\133\179\239\188\140\229\187\186\232\174\174\229\133\136\229\175\188\229\135\186\229\189\147\229\137\141\232\183\175\229\190\132")
  Controller:_Visible("Confirmation", false)
  if Controller.Dialog ~= "levels" then
    return false
  end
  Controller.WidgetBP.Editable_LevelQuery:SetText(self.Browser.Query)
  self:Refresh()
  Controller:_Visible("LevelBrowserOverlay", true)
  return true
end

function Match3LevelBrowserPanel:FillEntry(Index, EntryWidget)
  local Row = self.VisibleRows and self.VisibleRows[Index]
  if not Row or not EntryWidget then
    return
  end
  local Experience = Row.Experience
  local Number = Row.SourceNumber
  local bRegistered = Row.RegistrationStatus == "registered"
  local Identity = bRegistered and "\230\173\163\229\188\143\229\128\153\233\128\137" or Row.Kind == "diagnostic" and "\232\175\138\230\150\173\230\160\183\228\190\139" or "\229\174\158\233\170\140\228\189\147\233\170\140"
  local IndexText = Number and string.format("%03d", Number) or "\226\128\148"
  local Main = Number and string.format("\231\172\172%d\229\133\179 \194\183 %s", Number, Identity) or Row.Id .. " \194\183 " .. Identity
  if Experience and Experience.moves then
    Main = Main .. string.format(" \194\183 %d\230\173\165", Experience.moves)
  end
  local Detail = ""
  if Row.Kind == "diagnostic" then
    Detail = Row.StatusText or ""
  elseif bRegistered then
    Detail = (Experience and Experience.reviewed == true and "\229\183\178\229\174\161\230\160\184" or "\230\156\170\229\174\140\230\136\144\229\174\161\230\160\184") .. " \194\183 Editor\229\190\133\233\170\140\230\148\182"
  else
    Detail = "\230\156\186\229\136\182\229\143\151\233\153\144\239\188\154" .. Shorten(Experience and Experience.blocker or "\230\156\170\233\128\130\233\133\141\230\157\165\230\186\144")
  end
  local bKnown = Experience and Experience.knownPath ~= nil
  local Entry = EntryWidget
  if Entry.Text_Index then
    Entry.Text_Index:SetText(IndexText)
  end
  if Entry.Text_Main then
    Entry.Text_Main:SetText(Main)
  end
  if Entry.Text_Detail then
    Entry.Text_Detail:SetText(Detail)
    Entry.Text_Detail:SetVisibility("" ~= Detail and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
  if Entry.Text_Evidence then
    Entry.Text_Evidence:SetText(bKnown and "\230\156\137\233\128\154\229\133\179\232\183\175\229\190\132" or "\230\156\170\231\161\174\232\174\164\229\143\175\233\128\154\229\133\179")
    Tint(Entry.Text_Evidence, bKnown and RowColor.evidence or RowColor.pending)
  end
  local Background = Row.Kind == "diagnostic" and RowColor.diagnostic or bRegistered and RowColor.registered or RowColor.experimental
  Paint(Entry.RowRoot, Background)
  self:BindEntryClick(EntryWidget, Index)
end

function Match3LevelBrowserPanel:Refresh()
  if not self.Ready then
    return
  end
  local Controller = self.Controller
  local Rows, Stats = self.Browser:Matches(), self.Browser:Stats()
  self.VisibleRows = Rows
  Controller:_Text("Label_LevelFilter", Stats.FilterLabel)
  Controller:_Text("Text_LevelBrowserSummary", string.format("500\229\133\179 \194\183 \230\173\163\229\188\143%d \194\183 \229\174\158\233\170\140%d \194\183 \230\156\137\233\128\154\229\133\179\232\183\175\229\190\132%d", Stats.Registered, Stats.Experimental, Stats.KnownPath))
  Controller:_Text("Text_LevelBrowserStatus", "\229\174\161\230\160\184 / \233\128\154\229\133\179\232\175\129\230\141\174 / Editor\233\170\140\230\148\182\229\136\134\229\136\171\230\152\190\231\164\186\239\188\155\229\183\178\231\159\165\232\183\175\229\190\132\230\156\170\232\175\129\230\152\142\230\156\128\228\188\152\227\128\130\229\174\158\233\170\140\229\133\179\230\156\186\229\136\182\229\143\151\233\153\144\227\128\129\231\155\174\230\160\135\228\184\186\229\141\160\228\189\141\239\188\140\228\184\141\232\174\161\229\142\159\229\133\179\233\128\154\229\133\179\227\128\130")
  local LevelList = Controller.WidgetBP.UniFallView_Levels
  local bEmpty = 0 == #Rows
  Controller:_Visible("Text_LevelEmpty", bEmpty)
  LevelList:SetVisibility(bEmpty and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  if bEmpty then
    return
  end
  LevelList:BP_SetListItems(#Rows)
end

function Match3LevelBrowserPanel:SelectIndex(Index)
  local Row = self.VisibleRows and self.VisibleRows[Index]
  if not Row then
    return false
  end
  return self:Select(Row.Id)
end

function Match3LevelBrowserPanel:Goto(Value)
  local Controller = self.Controller
  local Row, Reason = self.Browser:Resolve(Value)
  if not Row then
    Controller:_Text("Text_LevelBrowserStatus", Reason)
    return false, Reason
  end
  if not self.Browser:IndexOfId(Row.Id) then
    self.Browser:SetFilter(Row.Kind == "diagnostic" and "diagnostic" or "campaign")
    self:Refresh()
  end
  local Index = self.Browser:IndexOfId(Row.Id)
  if Index then
    Controller.WidgetBP.UniFallView_Levels:BP_NavigateToItem(Index - 1)
    Controller:_Text("Text_LevelBrowserStatus", "\229\183\178\229\174\154\228\189\141\229\136\176 " .. Row.Id .. "\239\188\140\231\130\185\229\135\187\232\175\165\232\161\140\232\191\155\229\133\165")
  end
  return true
end

function Match3LevelBrowserPanel:Select(Value)
  local Controller = self.Controller
  if not (self.Ready and Controller.bActive) or Controller.Dialog ~= "levels" or Controller.Native and (Controller.Native.bCancelled or Controller.Native.bPlaying) then
    return false
  end
  local Row, Reason = self.Browser:Resolve(Value)
  if not Row then
    Controller:_Text("Text_LevelBrowserStatus", Reason)
    return false, Reason
  end
  Controller.SelectedLevelId, Controller.Mode = Row.LoadId or Row.Id, 1
  Controller.bDeferIntroductions = nil
  self:Hide()
  Controller:_Restart()
  return true
end

return Match3Failure.Expose(Match3LevelBrowserPanel)
