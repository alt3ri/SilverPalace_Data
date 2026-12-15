local c_UMG_SignIn_Activity_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SignIn_Activity_Main:OnInitialize()
  self.SIASystem = self:GetSubModuleSystem("SignInActivityUI")
  self.ActivityData = {}
  self.UILoadHandleTable = {}
  self.DynamicWidgetList = {}
  self.DynamicWidgetCreatingTable = {}
  self.BGLoadHandle = nil
  self.RoleInfoWidget = nil
  self.CurrentActivityID = nil
  self.CurrentBGWidgetName = nil
  self.CurrentGroupWidgetName = nil
  self.ItemAnimTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ItemAnimTimer:Bind(self, self.RoleInfoAnim)
  self.BindActivityDataUpdate = self.ParentSubModule:RegisterSignInActivityDataUpdateUIDelegate(self, self.UpdateInfo, false)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_SignIn_Activity_Main:OnUnInitialize()
  if self.BindActivityDataUpdate ~= nil then
    self.ParentSubModule:UnRegisterSignInActivityDataUpdateUIDelegate(self.BindActivityDataUpdate)
    self.BindActivityDataUpdate = nil
  end
  if nil ~= self.ItemAnimTimer then
    self.ItemAnimTimer:UnBind()
    self.ItemAnimTimer = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:ClearUILoadHandleTable()
  self.DynamicWidgetList = {}
  self.DynamicWidgetCreatingTable = {}
  self.CurrentActivityID = nil
  self.CurrentBGWidgetName = nil
  self.CurrentGroupWidgetName = nil
end

function c_UMG_SignIn_Activity_Main:OnShow()
  local ActivitySubModule = self:GetOtherSubModule("Activity")
  if nil ~= ActivitySubModule then
    ActivitySubModule:OnOtherActivitySubSystemActive(0, self)
  end
  self:UpdateInfo(true)
end

function c_UMG_SignIn_Activity_Main:OnHidden()
  for k, v in pairs(self.DynamicWidgetList) do
    self.ViewModel:CloseWidgetByID(v)
  end
  self.DynamicWidgetList = {}
  self.DynamicWidgetCreatingTable = {}
  self:ClearUILoadHandleTable()
  self.CurrentActivityID = nil
  self.CurrentBGWidgetName = nil
  self.CurrentGroupWidgetName = nil
  self.ViewModel:CloseWidget("UMG_Activity_Common_RoleInformation")
end

function c_UMG_SignIn_Activity_Main:OnCoreTick(DeltaTime)
  if self.ItemAnimTimer ~= nil and self.ItemAnimTimer:IsStart() then
    self.ItemAnimTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_SignIn_Activity_Main:UpdateInfo(bOnShow)
  if not bOnShow and not self.bIsShow then
    _SP.Logger.Log("[SignInActivityDebug] UpdateInfo IgnoreHiddenResponse")
    return
  end
  local SignInModule = self:GetOtherSubModule("SignInActivity")
  if nil == SignInModule then
    return
  end
  self.ActivityData = SignInModule:GetCurrentSignInActivityData()
  local WidgetName = self.SIASystem:GetSignWidgetInfo()
  if nil == WidgetName then
    return
  end
  local ActivityID = self.SIASystem:GetActivityID()
  local TitleObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Activity_Common_Title)
  if nil ~= TitleObject and self.ActivityData.bValid then
    TitleObject:SetContent(self.ActivityData.Name, self.ActivityData.Desc, self.ActivityData.StartTime, self.ActivityData.EndTime, true, true)
  end
  local bSameSignInPage = not bOnShow and self.CurrentActivityID == ActivityID and self.CurrentBGWidgetName == WidgetName.BGWidgetName and self.CurrentGroupWidgetName == WidgetName.GroupWidgetName
  if bSameSignInPage then
    local ItemGroupController = self.ViewModel:GetWidgetLuaObject(WidgetName.GroupWidgetName)
    local bItemGroupShowing = nil ~= ItemGroupController and ItemGroupController.bIsShowing == true
    _SP.Logger.Log("[SignInActivityDebug] UpdateInfo InPlaceRefresh ActivityID:%s GroupWidget:%s ItemGroupShowing:%s", tostring(ActivityID), tostring(WidgetName.GroupWidgetName), tostring(bItemGroupShowing))
    if bItemGroupShowing then
      ItemGroupController:UpdateItem()
    end
    return
  end
  _SP.Logger.Log("[SignInActivityDebug] UpdateInfo FullRebuild bOnShow:%s ActivityID:%s BGWidget:%s GroupWidget:%s", tostring(bOnShow), tostring(ActivityID), tostring(WidgetName.BGWidgetName), tostring(WidgetName.GroupWidgetName))
  for _, ControllerID in pairs(self.DynamicWidgetList) do
    self.ViewModel:CloseWidgetByID(ControllerID)
  end
  self.DynamicWidgetList = {}
  self.CurrentActivityID = ActivityID
  self.CurrentBGWidgetName = WidgetName.BGWidgetName
  self.CurrentGroupWidgetName = WidgetName.GroupWidgetName
  local CharacterData = self.SIASystem:GetDisplayCharacterData(ActivityID)
  if nil ~= CharacterData then
    local RoleInfoObject = self.ViewModel:GetWidgetLuaObject("UMG_Activity_Common_RoleInformation")
    if nil ~= RoleInfoObject then
      self.ViewModel:CloseWidget("UMG_Activity_Common_RoleInformation")
      self.WidgetBP.Slot_Info:ClearChildren()
      _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Info, self.WidgetBP, self.ControllerID, RoleInfoObject.WidgetBP, RoleInfoObject.ControllerID)
      RoleInfoObject:SetContent(CharacterData)
      self.RoleInfoWidget = RoleInfoObject.WidgetBP
      RoleInfoObject.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.ItemAnimTimer:Start(false, 0.1)
      self.ViewModel:OpenWidget("UMG_Activity_Common_RoleInformation")
    end
  else
    self.ViewModel:CloseWidget("UMG_Activity_Common_RoleInformation")
    self.WidgetBP.Slot_Info:ClearChildren()
    self.RoleInfoWidget = nil
  end
  local BGController = self.ViewModel:GetWidgetLuaObject(WidgetName.BGWidgetName)
  if BGController then
    self.ViewModel:CloseWidget(BGController.WidgetName)
    self.WidgetBP.Slot_Bg:ClearChildren()
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Bg, self.WidgetBP, self.ControllerID, BGController.WidgetBP, BGController.ControllerID)
    self.ViewModel:OpenWidget(BGController.WidgetName)
  else
    local BGLuaFile = "Module/MainModule_BigWorld/SM_BW_SignInActivityUI/Controller/c_UMG_7Day_Sign_BG_1"
    self:LoadDynamicWidget(WidgetName.BGWidgetName, BGLuaFile, self.WidgetBP.Slot_Bg, self.ParentSubModule.SubModuleConfig.BGWidgetPath)
  end
  local ItemGroupController = self.ViewModel:GetWidgetLuaObject(WidgetName.GroupWidgetName)
  if ItemGroupController then
    self.ViewModel:CloseWidget(ItemGroupController.WidgetName)
    self.WidgetBP.Slot_Item:ClearChildren()
    _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Item, self.WidgetBP, self.ControllerID, ItemGroupController.WidgetBP, ItemGroupController.ControllerID)
    ItemGroupController:SetItemAnimTime(self.WidgetBP.ItemAnimStartTime)
    self.ViewModel:OpenWidget(ItemGroupController.WidgetName)
  else
    local ItemGroupLuaFile = "Module/MainModule_BigWorld/SM_BW_SignInActivityUI/Controller/c_UMG_7Day_Sign_Item_1"
    self:LoadDynamicWidget(WidgetName.GroupWidgetName, ItemGroupLuaFile, self.WidgetBP.Slot_Item, self.ParentSubModule.SubModuleConfig.ItemLayoutWidgetPath)
  end
  if not bOnShow then
    self:PlayAnimation("Common_In")
  end
end

function c_UMG_SignIn_Activity_Main:LoadDynamicWidget(WidgetName, LuaFile, Slot, WidgetPathTemplate)
  local OriginalString = WidgetPathTemplate
  if _SP.SPUtil.IsNullOrEmpty(OriginalString) then
    return
  end
  if self.DynamicWidgetCreatingTable[WidgetName] then
    return
  end
  local DynamicWidgetPath = string.gsub(OriginalString, "{0}", WidgetName)
  local WidgetList = {
    {
      WidgetName = WidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = DynamicWidgetPath,
      ZOrder = 0,
      LuaFile = LuaFile
    }
  }
  local UILoadHandle
  if not self.UILoadHandleTable[WidgetName] or next(self.UILoadHandleTable[WidgetName]) == nil then
    UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, self.ParentSubModule, WidgetName)
    self.UILoadHandleTable[WidgetName] = UILoadHandle
  else
    UILoadHandle = self.UILoadHandleTable[WidgetName]
  end
  if nil == UILoadHandle then
    return
  end
  self.DynamicWidgetCreatingTable[WidgetName] = true
  UILoadHandle:BindWidgetCreatedEvent(self, self.OnDynamicWidgetCreated, Slot)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function c_UMG_SignIn_Activity_Main:OnDynamicWidgetCreated(ControllerIDList, Slot)
  for k, v in pairs(ControllerIDList) do
    local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(v)
    local Controller = self.ViewModel:GetWidgetLuaObjectByID(v)
    local WidgetName = Controller.WidgetName
    self.DynamicWidgetCreatingTable[WidgetName] = nil
    self.DynamicWidgetList[WidgetName] = v
    Slot:ClearChildren()
    _SP.UIUtil.AddChildToPanel(Slot, self.WidgetBP, self.ControllerID, Widget, v)
    self.ViewModel:OpenWidgetByID(v)
  end
end

function c_UMG_SignIn_Activity_Main:ClearUILoadHandleTable()
  for _, value in pairs(self.UILoadHandleTable) do
    value:ReleaseAll()
  end
  self.UILoadHandleTable = {}
  self.DynamicWidgetCreatingTable = {}
end

function c_UMG_SignIn_Activity_Main:RoleInfoAnim()
  if self.RoleInfoWidget == nil then
    return
  end
  self.RoleInfoWidget:SetVisibility(UE.ESlateVisibility.Visible)
  local Args = {
    WidgetBP = self.RoleInfoWidget,
    AnimationName = "Common_In"
  }
  self:PlayUserWidgetAnimation(Args)
end

return c_UMG_SignIn_Activity_Main
