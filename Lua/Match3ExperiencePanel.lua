local Prefix = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Failure = require(Prefix .. "Core/Match3Failure")
local Util = require(Prefix .. "Core/Match3Util")
local Journal = require(Prefix .. "Diagnostics/Match3PlayJournal")
local Catalog = require(Prefix .. "Catalog/Match3Catalog")
local Panel = {}
Panel.ContentRoot = "Script/" .. Prefix .. "Data/Experience/"

function Panel.New(Controller)
  return setmetatable({
    Controller = Controller,
    AutoWin = false,
    AutoLoss = false
  }, {__index = Panel})
end

function Panel:ReadContent(Relative)
  return Journal.Decode(_SP.LoadManager:LoadFileToString(self.ContentRoot .. Relative, "Match3GameTest.Experience", _SP.PathUtil.DirectoryType.Content))
end

function Panel:LoadIndex()
  local Ok, Reason = Failure.Try(function()
    local Index = self:ReadContent("Match3ExperienceIndex.json")
    self.Controller.LevelBrowserPanel.Browser:ApplyExperienceIndex(Index)
    self.Index = Index
  end)
  self.IndexReason = not Ok and tostring(Reason) or nil
  return Ok
end

function Panel:LoadLevel(Id)
  local Number = type(Id) == "string" and tonumber(Id:match("^Experience(%d%d%d)$"))
  local Row = Number and self.Index and self.Index.levels[Number]
  if not Row or Row.registered or Row.loadId ~= Id then
    return Failure.Reject("\230\156\170\231\159\165\229\174\158\233\170\140\228\189\147\233\170\140ID")
  end
  return self:ReadContent(Row.experimentalPath)
end

function Panel:CurrentEntry()
  local Controller = self.Controller
  local Id = Controller.Session and Controller.Session.board.level.id or Controller.SelectedLevelId
  local Number = Id and tonumber(Id:match("^Campaign(%d%d%d)$") or Id:match("^Experience(%d%d%d)$"))
  return Number and self.Index and self.Index.levels[Number]
end

function Panel:Message(Text)
  self.LastMessage = Text
  self:Refresh()
  self.Controller:_Log(Text)
end

function Panel:Bind()
  local Controller = self.Controller
  if not Controller.WidgetBP.Button_OpenLevels then
    return false
  end
  Controller:_Button("OpenLevels", function()
    if Controller.Dialog == "result" then
      Controller:_CloseResult()
    end
    Controller.LevelBrowserPanel:Open()
  end)
  Controller:_Button("KnownPath", function()
    self:KnownPath()
  end)
  Controller:_Button("AutoReplay", function()
    if not (not Controller.Dialog and Controller.Session and Controller.Native) or Controller.Native.bFaulted then
      return
    end
    if not Controller.ReplayRecord then
      Controller:_ReplayStep()
    end
    Controller.bAutoReplay = not Controller.bAutoReplay
    self:Refresh()
    self:Pump()
  end)
  Controller:_Button("StopReplay", function()
    if not Controller.ReplayRecord then
      return
    end
    Controller.bAutoReplay = false
    Controller:_Restart()
    self:Message("\229\155\158\230\148\190\229\183\178\229\129\156\230\173\162\239\188\155\229\189\147\229\137\141\233\128\137\229\133\179\229\183\178\233\135\141\229\188\128")
  end)
  Controller:_Button("ExportWin", function()
    self.AutoWin = not self.AutoWin
    self:Refresh()
  end)
  Controller:_Button("ExportLoss", function()
    self.AutoLoss = not self.AutoLoss
    self:Refresh()
  end)
  Controller:_Button("ExportPath", function()
    self:Export()
  end)
  Controller:_Button("ImportPath", function()
    self:Import()
  end)
  self:Refresh()
  return true
end

function Panel:Refresh()
  local Controller = self.Controller
  if not Controller.WidgetBP.Text_ExperienceStatus then
    return
  end
  local Entry = self:CurrentEntry()
  local Text = self.IndexReason and "\228\189\147\233\170\140\231\155\174\229\189\149\232\175\187\229\143\150\229\164\177\232\180\165\239\188\154" .. self.IndexReason or "\232\175\138\230\150\173\231\148\168\228\190\139 \194\183 \228\184\141\232\174\161\230\173\163\229\184\184\233\128\154\229\133\179"
  if Entry then
    local Targets = {}
    for _, Target in ipairs(Entry.targets) do
      Targets[#Targets + 1] = (Target.name or Target.tallyId) .. "\195\151" .. Target.count
    end
    Text = string.format("\231\172\172%d\229\133\179 \194\183 %s \194\183 %s \194\183 %s \194\183 Editor%s\n\230\157\165\230\186\144\239\188\154%s\239\188\140%d\230\173\165\239\188\155\231\155\174\230\160\135\239\188\154%s", Entry.number, Entry.registered and "\230\173\163\229\188\143\229\128\153\233\128\137" or "\229\174\158\233\170\140\228\189\147\233\170\140\239\188\136\228\184\141\232\174\161\229\142\159\229\133\179\233\128\154\229\133\179\239\188\137", Entry.reviewed == true and "\229\183\178\229\174\140\230\136\144\229\174\161\230\160\184" or "\230\156\170\229\174\140\230\136\144\229\174\161\230\160\184", Entry.knownPath and "\229\183\178\231\161\174\232\174\164\231\166\187\231\186\191\233\128\154\229\133\179\239\188\155\230\156\170\232\175\129\230\152\142\230\156\128\228\188\152" or "\230\156\170\231\161\174\232\174\164\229\143\175\233\128\154\229\133\179", true == Entry.editorAccepted and "\229\183\178\233\170\140\230\148\182" or "\229\190\133\233\170\140\230\148\182", Entry.mode, Entry.moves, table.concat(Targets, " / "))
    if not Entry.registered then
      Text = Text .. "\n\229\174\158\233\170\140\233\153\144\229\136\182\239\188\154\229\142\159\231\155\174\230\160\135\228\187\133\229\177\149\231\164\186\239\188\140\229\141\129\228\186\191\229\136\134\229\141\160\228\189\141\231\155\174\230\160\135/\232\175\138\230\150\173\229\186\147\229\173\152\239\188\155\229\164\141\230\157\130\230\156\186\229\136\182\228\184\141\230\137\167\232\161\140\239\188\140\233\149\191\231\155\152\230\151\160\230\140\150\229\156\176\233\152\182\230\174\181\227\128\130\232\175\166\230\131\133\232\167\129\233\128\137\229\133\179\229\143\138\229\175\188\229\135\186JSON\227\128\130"
    end
  end
  if Controller.ReplayRecord then
    Text = Text .. string.format("\n\229\155\158\230\148\190 %d/%d \194\183 %s", math.min((Controller.ReplayIndex or 1) - 1, #Controller.ReplayRecord.commands), #Controller.ReplayRecord.commands, Controller.bAutoReplay and "\232\135\170\229\138\168" or "\230\154\130\229\129\156/\229\141\149\230\173\165")
  end
  if self.LastMessage then
    Text = Text .. "\n" .. self.LastMessage
  end
  Controller:_Text("Text_ExperienceStatus", Text)
  for Name, Label in pairs({
    OpenLevels = "500\229\133\179\233\128\137\229\133\179",
    KnownPath = "\229\183\178\231\159\165\233\128\154\229\133\179\232\183\175\229\190\132",
    AutoReplay = Controller.bAutoReplay and "\230\154\130\229\129\156\229\155\158\230\148\190" or "\232\135\170\229\138\168\229\155\158\230\148\190",
    StopReplay = "\229\129\156\230\173\162\229\185\182\233\135\141\229\188\128",
    ExportWin = "\233\128\154\229\133\179\232\135\170\229\138\168\229\175\188\229\135\186\239\188\154" .. (self.AutoWin and "\229\188\128" or "\229\133\179"),
    ExportLoss = "\229\164\177\232\180\165\232\135\170\229\138\168\229\175\188\229\135\186\239\188\154" .. (self.AutoLoss and "\229\188\128" or "\229\133\179"),
    ExportPath = "\229\175\188\229\135\186\229\189\147\229\137\141\232\183\175\229\190\132JSON",
    ImportPath = "\229\175\188\229\133\165\229\185\182\229\155\158\230\148\190JSON"
  }) do
    Controller:_Text("Label_" .. Name, Label)
  end
  Controller.WidgetBP.Button_KnownPath:SetIsEnabled(nil ~= Entry and Entry.knownPath ~= nil)
end

function Panel:Export()
  local Controller = self.Controller
  if not Controller.Session then
    self:Message("\230\151\160\229\143\175\229\175\188\229\135\186\231\154\132\228\188\154\232\175\157")
    return false
  end
  local Result = Journal.Save(Controller.Session.board, Controller.Configuration, Controller.LastRejectedCommand)
  if Result.ok then
    Controller.WidgetBP.Editable_ReplayPath:SetText(Result.path)
    self:Message("\229\183\178\229\175\188\229\135\186Saved/" .. Result.path)
  else
    self:Message(Result.reason)
  end
  return Result.ok
end

function Panel:Terminal()
  local Controller, Board = self.Controller, self.Controller.Session.board
  if Controller.ReplayRecord then
    return
  end
  local Key = tostring(Controller.Generation) .. ":" .. Board.revision
  if self.ExportedTerminal == Key then
    return
  end
  if Board.status == "won" and self.AutoWin or Board.status == "lost" and self.AutoLoss then
    self.ExportedTerminal = Key
    self:Export()
  end
end

function Panel:Install(Record)
  local Controller = self.Controller
  if not Controller.bActive or Controller.Dialog or Controller.Native and Controller.Native.bPlaying then
    return false
  end
  local Ok, Prepared = Failure.Try(Journal.Prepare, Record, Catalog, function(Id)
    return Controller:_LoadLevel(Id)
  end)
  if not Ok then
    self:Message("\229\175\188\229\133\165\230\139\146\231\187\157\239\188\140\229\189\147\229\137\141\229\177\128\228\191\157\231\149\153\239\188\154" .. tostring(Prepared):match([[
^[^
]*]]))
    return false
  end
  local Id = Prepared.replay.level.id
  local Row = Controller.LevelBrowserPanel.Browser.ById[Id]
  if not Row and Id:match("^Experience%d%d%d$") then
    Row = Controller.LevelBrowserPanel.Browser.ById[Id:gsub("Experience", "Campaign")]
  end
  Controller.SelectedLevelId = Row and (Row.LoadId or Row.Id) or nil
  Controller.Mode, Controller.PendingReplay = 1, Prepared
  Controller:_Restart()
  if Controller.InitializationFailure then
    return false
  end
  Controller.bAutoReplay = true
  self:Message("\232\183\175\229\190\132\229\183\178\231\139\172\231\171\139\229\164\141\233\170\140\239\188\155\229\188\128\229\167\139\230\140\137\229\174\158\233\153\133\232\161\168\231\142\176\233\128\144\229\145\189\228\187\164\229\155\158\230\148\190\239\188\136\233\133\141\231\189\174\229\183\174\229\188\130\229\143\170\228\189\156\232\175\138\230\150\173\239\188\140\228\184\141\228\187\163\232\161\168\231\148\187\233\157\162\229\183\178\233\170\140\230\148\182\239\188\137")
  self:Pump()
  return true
end

function Panel:Import()
  local Controller = self.Controller
  local Ok, Record = Failure.Try(function()
    local Path, Reason = Journal.Path(tostring(Controller.WidgetBP.Editable_ReplayPath:GetText()))
    if not Path then
      return Failure.Reject(Reason)
    end
    return Journal.Decode(_SP.LoadManager:LoadFileToString(Path, "Match3GameTest.Path", _SP.PathUtil.DirectoryType.Saved))
  end)
  if not Ok then
    self:Message("JSON\232\175\187\229\143\150\229\164\177\232\180\165\239\188\140\229\189\147\229\137\141\229\177\128\228\191\157\231\149\153\239\188\154" .. tostring(Record):match([[
^[^
]*]]))
    return false
  end
  return self:Install(Record)
end

function Panel:KnownPath()
  local Entry = self:CurrentEntry()
  if not Entry or not Entry.knownPath then
    self:Message("\230\156\172\229\133\179\229\176\154\230\151\160\229\183\178\233\170\140\232\175\129\233\128\154\229\133\179\232\183\175\229\190\132")
    return false
  end
  local Ok, Record = Failure.Try(self.ReadContent, self, Entry.knownPath.path)
  if not Ok then
    self:Message("\229\183\178\231\159\165\232\183\175\229\190\132\232\175\187\229\143\150\229\164\177\232\180\165\239\188\154" .. tostring(Record))
    return false
  end
  return self:Install(Record)
end

function Panel:Pump()
  local Controller = self.Controller
  if self.Pumping then
    return
  end
  self.Pumping = true
  local Ok, Reason = Failure.Try(function()
    while Controller.bActive and Controller.bAutoReplay and Controller.ReplayRecord and not Controller.Dialog and Controller.Native and not Controller.Native.bPlaying and not Controller.Native.bFaulted and not Controller.Native.bCancelled do
      if not Controller.ReplayRecord.commands[Controller.ReplayIndex] then
        Controller.bAutoReplay = false
        local Expected = Controller.ReplayVerifiedBoard
        if Expected and Util.Encode(Controller.Session.board) ~= Util.Encode(Expected) then
          return Failure.Reject("\229\143\175\232\167\134\229\155\158\230\148\190\230\156\128\231\187\136\230\163\139\231\155\152\228\184\142\231\139\172\231\171\139\229\164\141\233\170\140\228\184\141\228\184\128\232\135\180")
        end
        self:Message("\229\155\158\230\148\190\229\174\140\230\136\144\239\188\155\231\187\136\230\128\129=" .. Controller.Session.board.status .. "\227\128\130\229\155\158\230\148\190\228\184\141\233\135\141\229\164\141\231\187\147\231\174\151\230\136\150\231\148\159\230\136\144\233\128\154\229\133\179\232\175\129\230\141\174\227\128\130")
        break
      end
      local Before = Controller.ReplayIndex
      Controller:_ReplayStep()
      if Controller.ReplayIndex == Before then
        Controller.bAutoReplay = false
        break
      end
    end
  end)
  self.Pumping = false
  if not Ok then
    Controller.bAutoReplay = false
    self:Message("\229\155\158\230\148\190\229\129\156\230\173\162\239\188\154" .. tostring(Reason))
  end
  self:Refresh()
end

return Failure.Expose(Panel)
