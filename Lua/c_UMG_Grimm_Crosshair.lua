local c_UMG_Grimm_Crosshair = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_Crosshair")

function c_UMG_Grimm_Crosshair:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.HasRegister = false
  self.CurAimmedList = {}
  self.AimmedList = {}
  self.PointIDList = {}
  self.PointID = 1
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.Overlay_InnerFrame)
  if Slot then
    self.OriginFrameSize = Slot:GetSize()
  end
  local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.VX)
  if Slot then
    self.OriginVXSize = Slot:GetSize()
  end
  if _SP.UIManager and _SP.UIManager.UIItemBPManager then
    self.LoadHandler = _SP.UIManager.UIItemBPManager:AsyncLoadAsset(self.ControllerID, self.ParentSubModule.SubModuleConfig.FrameCurvePath, self, self.OnFrameCurveLoaded)
    self.VXLoadHandler = _SP.UIManager.UIItemBPManager:AsyncLoadAsset(self.ControllerID, self.ParentSubModule.SubModuleConfig.VXScaleCurvePath, self, self.OnVXCurveLoaded)
  end
end

function c_UMG_Grimm_Crosshair:OnUnInitialize()
  if _SP.UIManager and _SP.UIManager.UIItemBPManager then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.LoadHandler)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.VXLoadHandler)
  end
end

function c_UMG_Grimm_Crosshair:OnShow()
  self.CurAimmedList = {}
  self.AimmedList = {}
  self.StartFocusFrame = false
  self.FocusTime = 0
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_01:DeactivateSystem()
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_02:DeactivateSystem()
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_03:DeactivateSystem()
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_04:DeactivateSystem()
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_TakePhoto:DeactivateSystem()
  self.WidgetBinding.VX_Visibility = UE.ESlateVisibility.Collapsed
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Grimm_Crosshair:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  if NavModule then
    for k in pairs(self.PointIDList) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.GrimmAiming, self.PointIDList[k])
      self.PointIDList[k] = nil
    end
  end
  self.CurAimmedList = {}
end

function c_UMG_Grimm_Crosshair:OnFrameCurveLoaded(Handle, LoadAsset)
  self.FrameCurve = LoadAsset
end

function c_UMG_Grimm_Crosshair:OnVXCurveLoaded(Handle, LoadAsset)
  self.VXCurve = LoadAsset
end

function c_UMG_Grimm_Crosshair:OnCoreTick(DeltaTime)
  if self.StartFocusFrame == true and self.EndFocusFrame == false and self.FrameCurve then
    self.FocusTime = self.FocusTime + DeltaTime * self.PlayRate
    local Scale = self.FrameCurve:GetFloatValue(self.FocusTime)
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.Overlay_InnerFrame)
    if Slot and Scale then
      Slot:SetSize(self.OriginFrameSize * Scale)
    end
    local VXScale = self.VXCurve:GetFloatValue(self.FocusTime)
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.VX)
    if Slot and VXScale then
      Slot:SetSize(self.OriginVXSize * VXScale)
    end
  end
end

function c_UMG_Grimm_Crosshair:UMG_Grimm_SkillUI_InnerFrame_Frame_In_OnAnimationEnd()
  self.EndFocusFrame = true
  self:PlayAnimation("OuterFrame_In")
  local args = {
    WidgetBP = self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame,
    AnimationName = "OuterFrame_In"
  }
  self:PlayUserWidgetAnimation(args)
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_01:ActivateSystem(true)
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_02:ActivateSystem(true)
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_03:ActivateSystem(true)
  self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_04:ActivateSystem(true)
  self.WidgetBinding.VX_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
end

function c_UMG_Grimm_Crosshair:ShowCrosshair(bHas, bSame)
  if bSame and bHas then
    if self.StartFocusFrame == false and self.AimmingTime then
      if self.PlayRate == nil and self.AimmingTime ~= nil then
        self.PlayRate = (self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.Frame_In:GetEndTime() - self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.Frame_In:GetStartTime()) / self.AimmingTime
      end
      if self.PlayRate == nil then
        self.PlayRate = 1
      end
      self.FocusTime = 0
      self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame:SetRenderOpacity(1)
      self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.StartFocusFrame = true
      self.EndFocusFrame = false
      local args = {
        WidgetBP = self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame,
        AnimationName = "Frame_In"
      }
      self:PlayAnimByRate(args, self.PlayRate)
      self:PlayAnimation("Common_In")
    end
  else
    if true == self.EndFocusFrame then
      self.StartFocusFrame = false
      self.EndFocusFrame = false
      self.WidgetBP:StopAllAnimations()
      self:PlayAnimation("TakePhoto_In")
      local args = {
        WidgetBP = self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame,
        AnimationName = "TakePhoto_In"
      }
      self:PlayUserWidgetAnimation(args)
      self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_TakePhoto:ActivateSystem(true)
    elseif self.StartFocusFrame == true then
      self.StartFocusFrame = false
      self:StopUserWidgetAnimation(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame, "Frame_In")
      self.WidgetBP:StopAllAnimations()
      self:PlayAnimation("Close_In")
    end
    self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_01:DeactivateSystem()
    self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_02:DeactivateSystem()
    self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_03:DeactivateSystem()
    self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_Grimm_04:DeactivateSystem()
    self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.NS_UIFX_TakePhoto:DeactivateSystem()
    self.WidgetBinding.VX_Visibility = UE.ESlateVisibility.Collapsed
    local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
    if NavModule then
      for k in pairs(self.PointIDList) do
        NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.GrimmAiming, self.PointIDList[k])
        self.PointIDList[k] = nil
      end
    end
    self.CurAimmedList = {}
  end
end

function c_UMG_Grimm_Crosshair:PlayAnimByRate(args, PlayRate)
  local WidgetBP = args.WidgetBP
  local AnimationName = args.AnimationName
  local bIsReusable = args.bIsReusable
  local LuaObject = args.LuaObject
  local Callback = args.Callback
  local CallbackParams = args.CallbackParams or {}
  local AnimationParams = args.AnimationParams or {}
  local EventName = args.EventName
  local PlaybackSpeed = PlayRate
  if nil == PlaybackSpeed then
    PlaybackSpeed = 1
  end
  AnimationParams = {
    StartAtTime = AnimationParams.StartAtTime or 0,
    NumLoopsToPlay = AnimationParams.NumLoopsToPlay or 1,
    PlayMode = AnimationParams.PlayMode or 0,
    RestoreState = AnimationParams.RestoreState or false
  }
  if nil == WidgetBP then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayAnimation WidgetBP is nil")
    return false
  end
  local WidgetName = WidgetBP:GetName()
  self.CurrentPlayAnimationHandleIDMap[WidgetName] = self.CurrentPlayAnimationHandleIDMap[WidgetName] or {}
  local ViewModel = self.ParentSubModule:GetViewModel()
  if nil == ViewModel then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayUserWidgetAnimation ViewModel is nil")
    return false
  end
  local bPlaySuccess, AnimationTime = UE.USPUIFunctionLibrary.PlayUserWidgetAnimation(WidgetBP, AnimationName, AnimationParams.StartAtTime, AnimationParams.NumLoopsToPlay, AnimationParams.PlayMode, PlaybackSpeed, AnimationParams.RestoreState, 0, 0)
  if false == bPlaySuccess then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayUserWidgetAnimation PlayUserWidgetAnimation Failed selfWidgetName : %s AnimationName : %s", tostring(self.WidgetName), tostring(AnimationName))
    return false
  end
  local KeyName = tostring(WidgetBP:GetName()) .. tostring(AnimationName)
  if nil ~= self.CurrentPlayAnimationHandleIDMap[WidgetName][KeyName] then
    ViewModel:StopCheck_AnimationPlay(self.CurrentPlayAnimationHandleIDMap[WidgetName][KeyName])
    self.CurrentPlayAnimationHandleIDMap[WidgetName][KeyName] = nil
  end
  local HandleID = -1
  if nil ~= Callback and nil ~= LuaObject then
    HandleID = ViewModel:StartCheck_AnimationPlayOver_CallBack(WidgetBP, AnimationName, LuaObject, Callback, table.unpack(CallbackParams))
  else
    if nil == EventName then
      if WidgetBP == self.WidgetBP then
        EventName = AnimationName .. "_OnAnimationEnd"
      else
        EventName = WidgetBP:GetName() .. "_" .. AnimationName .. "_OnAnimationEnd"
      end
    end
    HandleID = ViewModel:StartCheck_AnimationPlayOver_Event(WidgetBP, AnimationName, self.ControllerID, EventName)
  end
  if HandleID < 0 then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayUserWidgetAnimation PlayUserWidgetAnimation Success AnimationName : %s HandleID is -1", tostring(AnimationName))
    return false
  end
  if _SP.GEnv.PrintViewModelEvent then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleControllerBase:PlayUserWidgetAnimation name : %s AnimationName : %s EndTime : %s HandleID : %s KeyName : %s", tostring(self.WidgetName), tostring(AnimationName), tostring(AnimationTime), tostring(HandleID), tostring(KeyName))
  end
  self.CurrentPlayAnimationHandleIDMap[WidgetName][KeyName] = HandleID
  return true
end

function c_UMG_Grimm_Crosshair:BuildSet(list)
  self.set = {}
  for k, v in pairs(list) do
    self.set[v] = true
  end
  return self.set
end

function c_UMG_Grimm_Crosshair:DiffIntList(newList, oldList)
  self.newSet = self:BuildSet(newList)
  self.oldSet = self:BuildSet(oldList)
  self.added = {}
  self.removed = {}
  for k, v in pairs(newList) do
    if not self.oldSet[v] then
      table.insert(self.added, v)
    end
  end
  for k, v in pairs(oldList) do
    if not self.newSet[v] then
      table.insert(self.removed, v)
    end
  end
  return self.added, self.removed
end

function c_UMG_Grimm_Crosshair:ShowCrosshairShot(CharacterInfo)
  if not CharacterInfo then
    return
  end
  if self.GrimmAimWidth == nil then
    self.GrimmAimWidth = CharacterInfo:GetGrimmScreenAimingWidth()
    self.GrimmAimHeight = CharacterInfo:GetGrimmScreenAimingHeight()
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.Overlay_InnerFrame)
    self.OriginFrameSize.X = self.GrimmAimWidth
    self.OriginFrameSize.Y = self.GrimmAimHeight
    Slot:SetSize(self.OriginFrameSize)
    local OutFrameWidth = CharacterInfo:GetGrimmOuterFrameWidth()
    local OutFrameHeight = CharacterInfo:GetGrimmOuterFrameHeight()
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.CanvasPanel_1)
    local WidgetSize = _SP.TypeConversion.toUEVector2D(_SP.BaseType.FVector2D:new(OutFrameWidth, OutFrameHeight))
    Slot:SetSize(WidgetSize)
    local VXWidth = CharacterInfo:GetGrimmSpecialFrameWidth()
    local VXHeight = CharacterInfo:GetGrimmSpecialFrameHeight()
    local Slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.VX)
    self.OriginVXSize.X = VXWidth
    self.OriginVXSize.Y = VXHeight
    Slot:SetSize(self.OriginVXSize)
  end
  if nil == self.AimmingTime then
    self.AimmingTime = CharacterInfo:GetGrimmFocusTime()
    if 0 == self.AimmingTime then
      self.AimmingTime = 3
      _SP.Logger.LogWarn("c_UMG_Grimm_Crosshair: self.AimmingTime is 0")
    end
  end
  if self.HasRegister == false then
    self.HasRegister = true
    CharacterInfo:RegisterGrimmWidget(self.WidgetBP.UMG_Grimm_SkillUI_InnerFrame.Overlay_InnerFrame)
  end
  if CharacterInfo:GrimmIsInAimmingState() then
    self.AimmedList = CharacterInfo:GetBeAimmedTargetsByGrimm():ToTable()
    if #self.AimmedList > 0 then
      _SP.Logger.Log("c_UMG_Grimm_Crosshair Not Empty " .. self.AimmedList[1])
    end
    self.AddList, self.RemoveList = self:DiffIntList(self.AimmedList, self.CurAimmedList)
    self.CurAimmedList = self.AimmedList
    local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
    if NavModule then
      for i = 1, #self.RemoveList do
        if self.PointIDList[self.RemoveList[i]] then
          NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.GrimmAiming, self.PointIDList[self.RemoveList[i]])
          self.PointIDList[self.RemoveList[i]] = nil
        end
      end
      for i = 1, #self.AddList do
        local NavParam = NavModule:GetNavParam()
        NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
        NavParam.bAutoExitNav = true
        NavParam.bTrackOnBorder = true
        NavParam.ConsumerID = self.AddList[i]
        NavParam.SocketName = ""
        NavParam.OffsetLocationX = 0
        NavParam.OffsetLocationY = 0
        NavParam.OffsetLocationZ = 0
        NavParam.FunctionConsumerType = UE.ESPActorType.e_at_Monster
        NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.GrimmAiming, self.PointID, NavParam)
        self.PointIDList[self.AddList[i]] = self.PointID
        self.PointID = self.PointID + 1
      end
    end
  end
end

return c_UMG_Grimm_Crosshair
