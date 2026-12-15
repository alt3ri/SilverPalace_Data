local s_CSM_BDUI_DynamicUILoader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BDUI_DynamicUILoader:OnConstruct(waitingList)
  self.LuaEventHandle_RequestLoadUI = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnQTERequestLoadUI, self, self.LoadUI)
  self.LuaEventHandle_RequestUnLoadUI = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnQTERequestUnloadUI, self, self.UnLoadUI)
  self.LuaEventHandle_RequestShowUI = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnQTERequestShowUI, self, self.OnShowUI)
  self.LuaEventHandle_RequestHideUI = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnQTESuccessOrFailed, self, self.OnHideUI)
  self.BattleDynamicUICppSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPQTESystem.StaticClass())
  self.OnQTEEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnQTEUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ControllerIDS = {}
  self.Widgets = {}
  self.LoadHandles = {}
  self.CurShowID = nil
end

function s_CSM_BDUI_DynamicUILoader:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.LuaEventHandle_RequestLoadUI)
  _SP.CppEventCenter:UnRegisterCppEvent(self.LuaEventHandle_RequestUnLoadUI)
  _SP.CppEventCenter:UnRegisterCppEvent(self.LuaEventHandle_RequestShowUI)
  _SP.CppEventCenter:UnRegisterCppEvent(self.LuaEventHandle_RequestHideUI)
  for key, value in pairs(self.LoadHandles) do
    self:UnLoadUI(key)
  end
  if self._TickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
    self._TickHandle = nil
  end
end

function s_CSM_BDUI_DynamicUILoader:LoadUI(InDynamicID)
  if self.LoadHandles[InDynamicID] ~= nil then
    _SP.Logger.Log("s_CSM_BDUI_DynamicUILoader:LoadUI InDynamicID : %s is loaded", tostring(InDynamicID))
    return
  end
  self.LoadHandles[InDynamicID] = {}
  self.ControllerIDS[InDynamicID] = {}
  self.Widgets[InDynamicID] = {}
  local Result = false
  self.SPQTERow = UE.FSPQTERow()
  Result = self.BattleDynamicUICppSystem:GetQTERowByID(InDynamicID, self.SPQTERow)
  if false == Result then
    _SP.Logger.LogError("s_CSM_BDUI_DynamicUILoader:LoadUI InDynamicID : %s in GetQTERowByID is nil", tostring(InDynamicID))
    self.BattleDynamicUICppSystem:OnLoadUIFinished(InDynamicID)
    return
  end
  if self.SPQTERow then
    local Handle
    local QTETableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleUIInfoTable, self.SPQTERow.UIID)
    if QTETableRow then
      local PCSlots = QTETableRow.PCSlots
      local MobileSlots = QTETableRow.MobileSlots
      local QTESlots = {}
      local PCSlotIcons = QTETableRow.PCSlotTransIDs
      local SlotIconsCount = 0
      local PCSlotIcon
      local GamepadSlotIcons = QTETableRow.GamepadSlotTransIDs
      local GamePadSlotIcon
      for i = 1, #MobileSlots do
        QTESlots[#QTESlots + 1] = MobileSlots[i]
      end
      for i = 1, #PCSlots do
        QTESlots[#QTESlots + 1] = PCSlots[i]
      end
      for i = 1, #QTESlots do
        if i > #MobileSlots and QTESlots[i] ~= _SP.DataManager.DataEnumTypeConfig.QTEType.None then
          local LoadInfoTbl = self.SubModuleConfig.WidgetPanelList_Dynamic
          if nil == LoadInfoTbl then
            _SP.Logger.LogError("s_CSM_BDUI_DynamicUILoader:LoadUI StyleID : %s is wrong", tostring(4))
            self.BattleDynamicUICppSystem:OnLoadUIFinished(InDynamicID)
            return
          end
          SlotIconsCount = SlotIconsCount + 1
          if PCSlotIcons and PCSlotIcons[SlotIconsCount] then
            PCSlotIcon = PCSlotIcons[SlotIconsCount]
          else
            PCSlotIcon = "None"
          end
          if GamepadSlotIcons and GamepadSlotIcons[SlotIconsCount] then
            GamePadSlotIcon = GamepadSlotIcons[SlotIconsCount]
          else
            GamePadSlotIcon = "None"
          end
          Handle = _SP.UIManager:RequestUILoadHandle({LoadInfoTbl}, self.ParentSubModule, "s_CSM_BDUI_DynamicUILoader")
          self.LoadHandles[InDynamicID][#self.LoadHandles[InDynamicID] + 1] = Handle
          Handle:BindWidgetCreatedEvent(self, self.OnWidgetCreated, i, QTESlots[i], PCSlotIcon, GamePadSlotIcon)
          Handle:LoadWidget()
          Handle:CreateWidget(InDynamicID)
        end
      end
    end
  end
end

function s_CSM_BDUI_DynamicUILoader:UnLoadUI(InDynamicID)
  if self.LoadHandles[InDynamicID] == nil then
    _SP.Logger.Log("s_CSM_BDUI_DynamicUILoader:UnLoadUI InDynamicID : %s LoadHandles is nil", tostring(InDynamicID))
    return
  end
  self.Widgets[InDynamicID] = nil
  for i = 1, #self.LoadHandles[InDynamicID] do
    self.LoadHandles[InDynamicID][i]:ReleaseAll()
  end
  for i = 1, #self.ControllerIDS[InDynamicID] do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(self.ControllerIDS[InDynamicID][i])
  end
  self.LoadHandles[InDynamicID] = nil
  self.ControllerIDS[InDynamicID] = nil
end

function s_CSM_BDUI_DynamicUILoader:OnShowUI(InDynamicID)
  if self.Widgets[InDynamicID] == nil then
    _SP.Logger.LogError("s_CSM_BDUI_DynamicUILoader:OnShowUI InDynamicID : %s Widgets is nil", tostring(InDynamicID))
    return
  end
  if self.CurShowID == InDynamicID then
    _SP.Logger.Log("s_CSM_BDUI_DynamicUILoader:OnShowUI InDynamicID : %s has been showed", tostring(InDynamicID))
    return
  end
  if nil ~= self._TickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
    self._TickHandle = nil
  end
  self._TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.TickSetTimerProgress)
  self.ViewModel:OpenWidget("UMG_Common_QTEMain")
  local SM_Common_UISkillButton = self:GetOtherSubModule("UISkillButton")
  if SM_Common_UISkillButton then
    local SkillLuaObject = SM_Common_UISkillButton:GetViewModel():GetWidgetLuaObject("UMG_SkillCharacter")
    if SkillLuaObject then
      SkillLuaObject:PlayAnimation("Common_Out")
    end
  end
  local SM_CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if SM_CommonUISubModule then
    local UMG_ReactorWidgetLuaObject = SM_CommonUISubModule:GetViewModel():GetWidgetLuaObject("UMG_ReactorWidget")
    if UMG_ReactorWidgetLuaObject then
      UMG_ReactorWidgetLuaObject:PlayAnimation("Common_Out_pc")
    end
    local SkillLuaObject = SM_CommonUISubModule:GetViewModel():GetWidgetLuaObject("UMG_MainHeadList")
    if SkillLuaObject then
      SkillLuaObject:PlayAnimation("Common_Out")
    end
    local HeadLuaObject = SM_CommonUISubModule:GetViewModel():GetWidgetLuaObject("UMG_MainHeadList_New")
    if HeadLuaObject then
      HeadLuaObject:PlayAnimation("Common_Out")
    end
  end
  for k, v in pairs(self.Widgets[InDynamicID]) do
    self:AddChildToQTEMainPanel(v, k)
  end
  self.CurShowID = InDynamicID
  local ControllerIDList = self.ControllerIDS[InDynamicID] or 0
  for i = 1, #ControllerIDList do
    local MainController = self.ViewModel:GetWidgetLuaObjectByID(ControllerIDList[i])
    if nil ~= MainController then
      self.ViewModel:OpenWidgetByID(ControllerIDList[i])
    end
  end
end

function s_CSM_BDUI_DynamicUILoader:OnHideUI(InSuccess)
  self.CurShowID = nil
  self.OnQTEEnd:Broadcast(InSuccess)
  local SM_Common_UISkillButton = self:GetOtherSubModule("UISkillButton")
  if SM_Common_UISkillButton then
    local SkillLuaObject = SM_Common_UISkillButton:GetViewModel():GetWidgetLuaObject("UMG_SkillCharacter")
    if SkillLuaObject then
      SkillLuaObject.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      SkillLuaObject:PlayAnimation("Common_In")
    end
  end
  local SM_CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if SM_CommonUISubModule then
    local UMG_ReactorWidgetLuaObject = SM_CommonUISubModule:GetViewModel():GetWidgetLuaObject("UMG_ReactorWidget")
    if UMG_ReactorWidgetLuaObject then
      UMG_ReactorWidgetLuaObject:PlayAnimation("Common_In_pc")
    end
    local SkillLuaObject = SM_CommonUISubModule:GetViewModel():GetWidgetLuaObject("UMG_MainHeadList")
    if SkillLuaObject then
      SkillLuaObject.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      SkillLuaObject:PlayAnimation("Common_In")
    end
    local HeadLuaObject = SM_CommonUISubModule:GetViewModel():GetWidgetLuaObject("UMG_MainHeadList_New")
    if HeadLuaObject then
      HeadLuaObject.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      HeadLuaObject:PlayAnimation("Common_In")
    end
  end
end

function s_CSM_BDUI_DynamicUILoader:OnRealHideUI()
  self.ViewModel:CloseWidget("UMG_Common_QTEMain")
  self:RemoveAllSlots()
  if self._TickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
    self._TickHandle = nil
  end
end

function s_CSM_BDUI_DynamicUILoader:OnWidgetCreated(ControllerIDList, InDynamicID, SlotIndex, QTEType, PCSlotIcon, GamePadSlotIcon)
  _SP.Logger.LogWithGFrameNumber("s_CSM_BDUI_DynamicUILoader:OnWidgetCreated InDynamicID : %s", tostring(InDynamicID))
  self.BattleDynamicUICppSystem:OnLoadUIFinished(InDynamicID)
  local ControllerID = ControllerIDList[1]
  if nil == ControllerID then
    _SP.Logger.LogError("s_CSM_BDUI_DynamicUILoader:OnWidgetCreated InDynamicID : %s ControllerID is nil", tostring(InDynamicID))
    return
  end
  self.ControllerIDS[InDynamicID][#self.ControllerIDS[InDynamicID] + 1] = ControllerID
  local WidgetController = _SP.UIManager:GetViewModel(self.ParentSubModule.ViewModelID):GetWidgetLuaObjectByID(ControllerID)
  if nil == WidgetController then
    _SP.Logger.LogError("s_CSM_BDUI_DynamicUILoader:OnWidgetCreated InDynamicID : %s WidgetController is nil", tostring(InDynamicID))
    return
  end
  self.Widgets[InDynamicID][SlotIndex] = WidgetController.WidgetBP
  WidgetController:InitializeFromSystem(InDynamicID, SlotIndex, QTEType, PCSlotIcon, GamePadSlotIcon)
end

function s_CSM_BDUI_DynamicUILoader:AddChildToQTEMainPanel(widget, pos)
  local mainWidget = self.ViewModel:GetWidgetBlueprintObject("UMG_Common_QTEMain")
  local posSlot = self.ParentSubModule.SubModuleConfig.ChildPos[pos]
  if mainWidget and mainWidget[posSlot] then
    mainWidget[posSlot]:AddChild(widget)
  end
end

function s_CSM_BDUI_DynamicUILoader:RemoveAllSlots()
  local mainWidget = self.ViewModel:GetWidgetBlueprintObject("UMG_Common_QTEMain")
  local posSlots = self.ParentSubModule.SubModuleConfig.ChildPos
  for k, v in pairs(posSlots) do
    if mainWidget and mainWidget[v] then
      mainWidget[v]:ClearChildren()
    end
  end
end

function s_CSM_BDUI_DynamicUILoader:GetQTEData(DynamicID)
  local SPQTERow = UE.FSPQTERow()
  local Result = self.BattleDynamicUICppSystem:GetQTERowByID(DynamicID, SPQTERow)
  return SPQTERow, Result
end

function s_CSM_BDUI_DynamicUILoader:TickSetTimerProgress(deltaTime)
  self.ProgerssPercent = self.BattleDynamicUICppSystem:GetQTEProgress()
  self.TimeValue, self.TimeLimit = self.BattleDynamicUICppSystem:GetQTETime(0, 0)
  self.TimePercent = self.TimeValue / self.TimeLimit
  self.OnQTEUpdate:Broadcast(self.ProgerssPercent, self.TimePercent, deltaTime, self.TimeValue, self.TimeLimit)
end

function s_CSM_BDUI_DynamicUILoader:RegisterOnQTEEndDelegate(luaobject, callback, ...)
  return self.OnQTEEnd:Register(luaobject, callback, ...)
end

function s_CSM_BDUI_DynamicUILoader:UnRegisterOnQTEEndDelegate(bindId)
  self.OnQTEEnd:UnRegister(bindId)
end

function s_CSM_BDUI_DynamicUILoader:RegisterOnQTEUpdateDelegate(luaobject, callback, ...)
  return self.OnQTEUpdate:Register(luaobject, callback, ...)
end

function s_CSM_BDUI_DynamicUILoader:UnRegisterOnQTEUpdateDelegate(bindId)
  self.OnQTEUpdate:UnRegister(bindId)
end

function s_CSM_BDUI_DynamicUILoader:GetQTEProgress()
  return self.BattleDynamicUICppSystem:GetQTEProgress()
end

return s_CSM_BDUI_DynamicUILoader
