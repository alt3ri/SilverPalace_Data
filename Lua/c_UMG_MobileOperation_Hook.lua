local c_UMG_MobileOperation_Hook = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_Base")
local HookIconPath = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_focusbutton_hook.icon_submodule_focusbutton_hook"
local TrapIconPath = "/Game/UI/Common/Atlas/Icon/HUDOperation/T_HUDOperation_Trap.T_HUDOperation_Trap"

function c_UMG_MobileOperation_Hook:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.bShouldShowHook = false
  self.bHasValidHook = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CurrentHookIconPath = nil
  self.CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.SpecialMoveSystem = CommonUISubModule:GetSubModuleSystem("SpecialMove")
    if self.SpecialMoveSystem and self.SpecialMoveSystem.OnHasValidHookChanged then
      self.OnHasValidHookChangedHandle = self.SpecialMoveSystem.OnHasValidHookChanged:Register(self, self.OnHasValidHookChanged)
      self.bHasValidHook = self.SpecialMoveSystem:CheckValidHookNotBroadcast()
    end
  end
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self:TryBindUIHookAction()
  self:RefreshHookState()
end

function c_UMG_MobileOperation_Hook:TryBindUIHookAction()
  if self.UIHookActionSystem then
    return
  end
  local Module = self:GetOtherSubModule("InteractingObjectSubModule")
  local System = Module and Module:GetSubModuleSystem("UIHookAction")
  if System and System.OnCurrentUIActionChanged then
    self.UIHookActionSystem = System
    self.CurrentUIActionChangedHandle = System:BindOnCurrentUIActionChanged(self, self.RefreshHookState)
  end
end

function c_UMG_MobileOperation_Hook:OnUnInitialize()
  self.IconLoader:UnInitializeIconLoader()
  self.IconLoader = nil
  self.CurrentHookIconPath = nil
  if self.OnHasValidHookChangedHandle then
    self.SpecialMoveSystem.OnHasValidHookChanged:UnRegister(self.OnHasValidHookChangedHandle)
    self.OnHasValidHookChangedHandle = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  if self.UIHookActionSystem then
    self.UIHookActionSystem:UnBindOnCurrentUIActionChanged(self.CurrentUIActionChangedHandle)
    self.CurrentUIActionChangedHandle = nil
    self.UIHookActionSystem = nil
  end
  self.UIHookActionID = nil
end

function c_UMG_MobileOperation_Hook:ShouldOpenWidget()
  return self.bShouldShowHook and self.CurrentWorldState == UE.EWorldState.EWS_Normal
end

function c_UMG_MobileOperation_Hook:OnHasValidHookChanged(bShow)
  self.bHasValidHook = bShow
  self:RefreshHookState()
end

function c_UMG_MobileOperation_Hook:RefreshHookState()
  if self.bExecutingUIHookAction then
    return
  end
  self.UIHookActionID = self.UIHookActionSystem and self.UIHookActionSystem:GetCurrentUIActionID()
  self.bShouldShowHook = self.UIHookActionID ~= nil or self.bHasValidHook
  local bCanExecute = self.UIHookActionID == nil or self.UIHookActionSystem:CanExecuteUIAction(self.UIHookActionID)
  self.WidgetBP.SPButton_Click:SetIsEnabled(bCanExecute)
  if self:ShouldOpenWidget() then
    self:RefreshHookColor()
    self:RefreshHookIcon()
    self:TryOpenWidget()
  else
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_MobileOperation_Hook:OnShow()
  self:RefreshHookColor()
  self:RefreshHookIcon()
end

function c_UMG_MobileOperation_Hook:RefreshHookIcon()
  local IconPath = self.UIHookActionID ~= nil and TrapIconPath or HookIconPath
  if self.CurrentHookIconPath == IconPath then
    return
  end
  self.CurrentHookIconPath = IconPath
  self.IconLoader:LoadIcon(IconPath, self, self.OnHookIconLoaded, IconPath)
end

function c_UMG_MobileOperation_Hook:OnHookIconLoaded(Texture, IconPath)
  if Texture and self.CurrentHookIconPath == IconPath then
    self.WidgetBP.Image_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_MobileOperation_Hook:RefreshHookColor()
  local ColorIndex = self.UIHookActionID ~= nil and 2 or 1
  local InnerColors = self.WidgetBP.ImageBgAdd_Color
  local OuterColors = self.WidgetBP.Image_Light_Color
  local bMissingConfig = false
  if InnerColors and ColorIndex <= InnerColors:Num() and self.WidgetBP.Image_BgAdd then
    self.WidgetBP.Image_BgAdd:SetColorAndOpacity(InnerColors:Get(ColorIndex))
  else
    bMissingConfig = true
  end
  local OuterNames = {
    "Image_Light",
    "Image_Light_Noise",
    "Image_Light_Line",
    "Image_Light_Line01",
    "Image_Bg_Glow"
  }
  if OuterColors and ColorIndex <= OuterColors:Num() then
    local Color = OuterColors:Get(ColorIndex)
    for _, Name in ipairs(OuterNames) do
      local Image = self.WidgetBP[Name]
      if Image then
        Image:SetColorAndOpacity(Color)
      else
        bMissingConfig = true
      end
    end
  else
    bMissingConfig = true
  end
  if bMissingConfig and not self.bWarnedHookColorConfig then
    self.bWarnedHookColorConfig = true
    _SP.Logger.LogWarn("c_UMG_MobileOperation_Hook:RefreshHookColor missing color arrays or image widgets in UMG_MobileOperation_Button_Hook")
  end
end

function c_UMG_MobileOperation_Hook:OnEnterWorldState(FromStateObj, ToStateObj)
  self.CurrentWorldState = ToStateObj.EWS
  self:TryBindUIHookAction()
  self:RefreshHookState()
end

function c_UMG_MobileOperation_Hook:BindEvent_SPButton_Click_OnPressed()
  if self.bExecutingUIHookAction or not self:ShouldOpenWidget() then
    return
  end
  if self.UIHookActionID ~= nil then
    self.bExecutingUIHookAction = true
    self.UIHookActionSystem:TryExecuteCurrentUIAction(self.UIHookActionID)
    self.bExecutingUIHookAction = false
    self:RefreshHookState()
    return
  end
  if self.InputSystemModule then
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_F)
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Key_F, 1, 1, true, UE.ESPInputTriggerType.Released)
  end
end

return c_UMG_MobileOperation_Hook
