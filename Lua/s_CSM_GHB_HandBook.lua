local s_CSM_GHB_HandBook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_GHB_HandBook:OnConstruct()
  self.OnNewGuideUnLocked = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGuideInfoUpdated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.NetDataWaitingHandle = nil
  self.NetWork = nil
  self.GuideNetData = {}
  self.SC_RES_READ_GUIDEHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_READ_GUIDE.cmd, self, self.OnReadRewardRes)
  self.SC_RES_GUIDE_INFOHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_GUIDE_INFO.cmd, self, self.OnGetGuideList)
end

function s_CSM_GHB_HandBook:OnInitializeNetworkData(waitingList)
  self.NetWork = self.ParentSubModule:GetSubModuleSystem("NetWork")
  if self.NetWork then
    self.NetDataWaitingHandle = self.NetWork:ReqGraphicGuideData(waitingList)
  end
end

function s_CSM_GHB_HandBook:OnInitialize()
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.GraphicHandBook)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFuncActive)
    self.SysControlHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFuncDeActive)
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    self.GloebalEventUnlockHandle = GlobalEventModule:RegisterUnlockConditionChange(self, self.OnUnlockConditionChange)
  end
end

function s_CSM_GHB_HandBook:OnSystemFuncActive(Params)
  if self.GuideParams then
    self.GuideParams = nil
    return
  end
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  if self.GuideParams then
    return
  end
  self.SwitcherHandle = Params.SwitcherHandle
  local TutorialUI = self.ParentSubModule:GetOtherSubModule("TutorialUI")
  if not TutorialUI then
    _SP.Logger.LogWarn("s_CSM_GHB_HandBook : TutorialUI is nil")
    return
  end
  local WidgetLua = TutorialUI:GetViewModel():GetWidgetLuaObject("UMG_Tutorial_Main")
  local HandbookParam = Params.ActiveParams.GraphicHandBook
  if HandbookParam then
    WidgetLua:InitSystemFuncParams(HandbookParam)
  end
  TutorialUI:GetViewModel():OpenWidget("UMG_Tutorial_Main")
end

function s_CSM_GHB_HandBook:OnUnlockConditionChange(UnlockConditionID)
  local GraphicGuideTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GraphicGuideTable)
  if not GraphicGuideTable then
    return
  end
  local ShortcutManager = self:GetSubModuleOtherSystem("ShortcutManager")
  for _, GuideCfg in pairs(GraphicGuideTable) do
    if GuideCfg.unlockCondition == UnlockConditionID and GuideCfg.Shortcut then
      ShortcutManager:StartGuide(GuideCfg.ID)
    end
  end
end

function s_CSM_GHB_HandBook:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function s_CSM_GHB_HandBook:OnSystemFuncDeActive(Params)
  local TutorialUI = self.ParentSubModule:GetOtherSubModule("TutorialUI")
  if not TutorialUI then
    _SP.Logger.LogWarn("s_CSM_GHB_HandBook : TutorialUI is nil")
    return
  end
  TutorialUI:GetViewModel():CloseWidget("UMG_Tutorial_Main")
end

function s_CSM_GHB_HandBook:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_GHB_HandBook:OnUnInitialize()
  self:EndWaitingHandle()
  _SP.NetWork:UnRegisterNetHandler(self.SC_RES_READ_GUIDEHandle)
  _SP.NetWork:UnRegisterNetHandler(self.SC_RES_GUIDE_INFOHandle)
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule and self.GloebalEventUnlockHandle then
    GlobalEventModule:UnregisterUnlockConditionChange(self.GloebalEventUnlockHandle)
    self.GloebalEventUnlockHandle = nil
  end
end

function s_CSM_GHB_HandBook:EndWaitingHandle()
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
    self.NetDataWaitingHandle = nil
  end
end

function s_CSM_GHB_HandBook:OnGetGuideList(MsgInfo)
  self:EndWaitingHandle()
  _SP.Logger.LogFormat("s_CSM_GHB_HandBook:OnGetGuideList", MsgInfo)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("s_CSM_GHB_HandBook:OnGetGuideList: Error" .. tostring(MsgInfo.result))
    return
  end
  for _, value in pairs(MsgInfo.guide_list) do
    self.GuideNetData[value.guide_id] = value
  end
end

function s_CSM_GHB_HandBook:OnReadRewardRes(MsgInfo)
  _SP.Logger.LogFormat("s_CSM_GHB_HandBook:OnReadRewardRes", MsgInfo.result)
  if 0 ~= MsgInfo.result then
    _SP.Logger.LogWarn("s_CSM_GHB_HandBook:OnGetGuideList: Error" .. tostring(MsgInfo.result))
    return
  end
  for _, value in pairs(MsgInfo.guide_info) do
    self.GuideNetData[value.guide_id] = value
  end
  self.OnNewGuideUnLocked:Broadcast()
end

function s_CSM_GHB_HandBook:ReqReadRewardByPopupGuideID(PopupGuideID)
  if type(PopupGuideID) ~= "number" or PopupGuideID <= 0 then
    return
  end
  local GraphicGuideTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GraphicGuideTable)
  if nil == GraphicGuideTable then
    _SP.Logger.LogWarn("s_CSM_GHB_HandBook:ReqReadRewardByPopupGuideID: P_GraphicGuideTable not found, PopupGuideID = %s", tostring(PopupGuideID))
    return
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  local ReadState = ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_READED
  local GuideIDs = {}
  for _, GuideCfg in pairs(GraphicGuideTable) do
    if GuideCfg.PopupGuideID == PopupGuideID and self:_CanReqReadReward(GuideCfg, GlobalEventModule, ReadState) then
      GuideIDs[#GuideIDs + 1] = GuideCfg.ID
    end
  end
  if 0 == #GuideIDs then
    _SP.Logger.LogFormat("s_CSM_GHB_HandBook:ReqReadRewardByPopupGuideID: no reward, PopupGuideID = %s", tostring(PopupGuideID))
    return
  end
  table.sort(GuideIDs)
  self:ReqReadGuides(GuideIDs)
end

function s_CSM_GHB_HandBook:_CanReqReadReward(GuideCfg, GlobalEventModule, ReadState)
  local UnlockCondition = GuideCfg.unlockCondition
  if UnlockCondition and 0 ~= UnlockCondition and (not GlobalEventModule or not GlobalEventModule:IsUnlockConditionReached(UnlockCondition)) then
    return false
  end
  local NetData = self.GuideNetData[GuideCfg.ID]
  local State = NetData and NetData.state or ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_INVALID
  return State ~= ReadState
end

function s_CSM_GHB_HandBook:ReqReadGuides(guide_id_table)
  _SP.Logger.LogFormat("s_CSM_GHB_HandBook:ReqReadGuides %s", table.concat(guide_id_table, ","))
  if not self.NetWork then
    return
  end
  self.NetWork:ReqReadReward(guide_id_table)
end

function s_CSM_GHB_HandBook:UpdateAllGuideData()
  self.OnGuideInfoUpdated:Broadcast()
end

function s_CSM_GHB_HandBook:GetGraphicGuideList()
  local Result = {}
  local GraphicGuideTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GraphicGuideTable)
  if nil == GraphicGuideTable then
    return Result
  end
  local C_GraphicGuideContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GraphicGuideContentTable)
  if nil == C_GraphicGuideContentTable then
    return Result
  end
  local GuideSteps = {}
  for StepID, ContentCfg in pairs(C_GraphicGuideContentTable) do
    if not GuideSteps[ContentCfg.GraphicGuideGroupID] then
      GuideSteps[ContentCfg.GraphicGuideGroupID] = {}
    end
    GuideSteps[ContentCfg.GraphicGuideGroupID][#GuideSteps[ContentCfg.GraphicGuideGroupID] + 1] = StepID
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  local insert = table.insert
  for _, GuideCfg in pairs(GraphicGuideTable) do
    if GlobalEventModule and GuideCfg.unlockCondition and 0 ~= GuideCfg.unlockCondition and not GlobalEventModule:IsUnlockConditionReached(GuideCfg.unlockCondition) then
      goto lbl_116
    else
    end
    local Type = GuideCfg.Type
    if nil == Result[Type] then
      Result[Type] = {}
    end
    if GuideSteps[GuideCfg.PopupGuideID] then
      insert(Result[Type], {
        ID = GuideCfg.ID,
        GuideCfg = self:GetGuideTableDataContentByID(GuideCfg.PopupGuideID),
        GuideSteps = GuideSteps[GuideCfg.PopupGuideID],
        State = self.GuideNetData[GuideCfg.ID] and self.GuideNetData[GuideCfg.ID].state or ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_INVALID,
        UnlockTime = 0
      })
    end
    ::lbl_116::
  end
  
  local function sort_rule(a, b)
    if a.State == ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_READED and b.State == ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_READED then
      return a.ID < b.ID
    elseif a.State == ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_READED then
      return false
    elseif b.State == ProtoCommMacroEnum.EnmGuideState.ENM_GUIDE_STATE_READED then
      return true
    end
    return a.ID < b.ID
  end
  
  for Type, GuideList in pairs(Result) do
    table.sort(GuideList, sort_rule)
  end
  return Result
end

function s_CSM_GHB_HandBook:GetGuideListByType(InType)
  local GraphicDT = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GraphicGuideTable)
  local Result = {}
  if nil == GraphicDT then
    return Result
  end
  local insert = table.insert
  for GuideID, GraphicCfg in pairs(GraphicDT) do
    if GraphicCfg.Type == InType and self.GuideNetData[GuideID].state then
      insert(Result, {
        ID = GuideID,
        Title = self:GetGuideDataTitleByID(GraphicCfg.PopupGuideID),
        GuideSteps = GraphicCfg.GuideSteps
      })
    end
  end
  return Result
end

function s_CSM_GHB_HandBook:GetGuideDataTitleByID(GroupID)
  local C_GraphicGuideContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GraphicGuideContentTable)
  if not C_GraphicGuideContentTable then
    _SP.Logger.LogCfgError("C_GraphicGuideContentTable", nil, nil, "s_CSM_GT_GuideData:OnGetGuideTableDataTitleByID: C_GraphicGuideContentTable not found !")
    return ""
  end
  local rows = {}
  for _, ContentCfg in pairs(C_GraphicGuideContentTable) do
    if ContentCfg.GraphicGuideGroupID == GroupID then
      table.insert(rows, ContentCfg)
    end
  end
  table.sort(rows, function(a, b)
    return a.Page < b.Page
  end)
  local row = rows and #rows > 0 and rows[1] or nil
  if nil == row then
    _SP.Logger.LogWarn("s_CSM_GT_GuideData:OnGetGuideTableDataTitleByID: C_GraphicGuideContentTable row not found by ID = %s", tostring(GroupID))
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(row.GuideTitle)
end

function s_CSM_GHB_HandBook:_GetPlatformContentColumnName()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return "HandleContent"
  end
  return "PCContent"
end

function s_CSM_GHB_HandBook:GetGuideTableDataContentByID(GroupID)
  local tableType = _SP.DataManager.DBConfig.TableType.C_GraphicGuideContentTable
  if not tableType then
    return {}
  end
  local C_GraphicGuideContentTable = _SP.DataManager:GetTable(tableType)
  if not C_GraphicGuideContentTable then
    _SP.Logger.LogCfgError("C_GraphicGuideContentTable", nil, nil, "s_CSM_GHB_HandBook:GetGuideTableDataContentByID: C_GraphicGuideContentTable not found !")
    return {}
  end
  local Result = {}
  for _, ContentCfg in pairs(C_GraphicGuideContentTable) do
    if ContentCfg.GraphicGuideGroupID == GroupID then
      table.insert(Result, {
        ID = ContentCfg.ID,
        Page = ContentCfg.Page,
        GuideIcon = ContentCfg.GuideIcon,
        GuideVideo = ContentCfg.GuideVideo,
        GuideContent = ContentCfg[self:_GetPlatformContentColumnName()],
        GuideTitle = ContentCfg.GuideTitle
      })
    end
  end
  table.sort(Result, function(a, b)
    return a.Page < b.Page
  end)
  return Result
end

return s_CSM_GHB_HandBook
