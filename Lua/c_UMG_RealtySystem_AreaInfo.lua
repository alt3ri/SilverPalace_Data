local BaseTypeUtil = require("Util.BaseTypeUtil")
local c_UMG_RealtySystem_AreaInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_AreaInfo:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Temp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ZoneID = nil
  self.MapID = nil
  self.RealtyMainUI = self.ParentSubModule:GetSubModuleSystem("RealtyMainUI")
  self.MapExplorationManger = self:GetOtherSubModule("MapExplorationManger")
  self.HouseModule = self:GetOtherSubModule("House")
  self.Popup = self:GetOtherSubModule("Popup")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ButtonDelegateEvents = {}
end

function c_UMG_RealtySystem_AreaInfo:OnUnInitialize()
  self:UnregisterDelegateEvent()
  self:_ReleaseHotspotLoad()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RealtySystem_AreaInfo:OnShow()
  self:InitDeviceHandle()
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:RefreshUI()
end

function c_UMG_RealtySystem_AreaInfo:OnHidden()
  self:UnInitDeviceHandle()
end

function c_UMG_RealtySystem_AreaInfo:OnInputDeviceChanged(DeviceType)
  self:SetWidgetLuaBindingValue("Btn_Temp_Visibility", DeviceType == UE.EHardwareDevicePrimaryType.Gamepad and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_AreaInfo:InitDeviceHandle()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_RealtySystem_AreaInfo:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RealtySystem_AreaInfo:SetBasicInfo(BasicInfo)
  if not BasicInfo then
    return
  end
  self.ZoneID = BasicInfo.ZoneID
  self.MapID = BasicInfo.MapID
  self.RealtyMainUI:SetSwitchAreaHouseIconControllerID(self.ZoneID, self.ControllerID, self.MapID)
end

function c_UMG_RealtySystem_AreaInfo:RefreshUI()
  if not self.ZoneID then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(self.ZoneID)
  if not HouseZoneData then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.WidgetBP.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(HouseZoneData.RealName))
  self.WidgetBP.Text_Name_Lock:SetText(_SP.MultiLanguageManager:GetLanguageTransData(HouseZoneData.RealName))
  local TopPriorityHouseType = self.RealtyMainUI:GetZoneTopPriorityHouseType(self.ZoneID)
  local ZoneNodeIconStateByHouseType = self.ParentSubModule.SubModuleConfig.ZoneNodeIconStateByHouseType
  local ZoneNodeIconState = self.ParentSubModule.SubModuleConfig.ZoneNodeIconState
  self.WidgetBP.SW_State:SetActiveWidgetIndex(ZoneNodeIconStateByHouseType[TopPriorityHouseType] or ZoneNodeIconState.Normal)
  self:RefreshPosition(HouseZoneData)
  self:RefreshTextures(HouseZoneData)
  self:RefreshLockState(HouseZoneData)
  self:RefreshCurrentlyArea(HouseZoneData)
  self:RegisterDelegateEvent()
end

function c_UMG_RealtySystem_AreaInfo:RefreshPosition(HouseZoneData)
  local BPSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP)
  local PosData = HouseZoneData.ZoneNamePos
  local MapBaseLength = self.ParentSubModule.SubModuleConfig.MapBaseLength
  local MapBaseWidth = self.ParentSubModule.SubModuleConfig.MapBaseWidth
  if not PosData then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  if BPSlot then
    BPSlot:SetAutoSize(true)
    local SafeAnchors = UE.FAnchors()
    SafeAnchors.Minimum = UE.FVector2D(0.5, 0.5)
    SafeAnchors.Maximum = UE.FVector2D(0.5, 0.5)
    BPSlot:SetAnchors(SafeAnchors)
    BPSlot:SetPosition(UE.FVector2D(PosData[1] - MapBaseLength * 0.5, PosData[2] - MapBaseWidth * 0.5))
    BPSlot:SetAlignment(UE.FVector2D(0.5, 0.5))
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_RealtySystem_AreaInfo:RefreshTextures(HouseZoneData)
  local ZoneTableData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseZone, self.ZoneID)
  if not ZoneTableData then
    return
  end
  local ZoneUnderlay = ZoneTableData.ZoneUnderlay
  if ZoneUnderlay and "" ~= ZoneUnderlay then
    self.IconLoader:LoadIcon(ZoneUnderlay, self, self.OnLoadUnderlay, self.WidgetBP.Img_Map)
  end
  local ZoneOutline = ZoneTableData.ZoneOutline
  if ZoneOutline and "" ~= ZoneOutline then
    self.IconLoader:LoadIcon(ZoneOutline, self, self.OnLoadOutline, self.WidgetBP.Img_Frame)
  end
  local ZoneHotspot = ZoneTableData.ZoneHotspot
  if ZoneHotspot and "" ~= ZoneHotspot then
    self:_ReleaseHotspotLoad()
    self.HotspotLoadHandle = _SP.LoadManager:AsyncLoadAsset(ZoneHotspot, self, self.OnLoadHotspot, {}, "HouseZoneHotspot_" .. self.ZoneID)
  end
end

function c_UMG_RealtySystem_AreaInfo:_ReleaseHotspotLoad()
  if self.HotspotLoadHandle and self.HotspotLoadHandle > 0 then
    _SP.LoadManager:ReleaseLoadHandle(self.HotspotLoadHandle)
  end
  self.HotspotLoadHandle = nil
end

function c_UMG_RealtySystem_AreaInfo:OnLoadUnderlay(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_RealtySystem_AreaInfo:OnLoadOutline(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_RealtySystem_AreaInfo:OnLoadHotspot(Handle, ItemIcon, ErrorCode)
  if self.HotspotLoadHandle == Handle then
    self.HotspotLoadHandle = nil
  end
  _SP.LoadManager:ReleaseLoadHandle(Handle)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_RealtySystem_AreaInfo:OnLoadHotspot load failed, Handle=%s, ErrorCode=%s", tostring(Handle), tostring(ErrorCode))
    return
  end
  if ItemIcon and self.WidgetBP and self.WidgetBP.IrregularButton then
    self.WidgetBP.IrregularButton:SetSourceTexture(ItemIcon)
  end
end

function c_UMG_RealtySystem_AreaInfo:RefreshLockState(HouseZoneData)
  local bIsUnlocked = self.MapExplorationManger:IsSubRegionUnLock(HouseZoneData.MapID or 0)
  if self.WidgetBP.Img_Frame then
    self.WidgetBP.Img_Frame:SetVisibility(bIsUnlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if bIsUnlocked then
    self.WidgetBP.Unlock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Unlock:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RealtySystem_AreaInfo:RefreshCurrentlyArea(HouseZoneData)
  local _, PlayerMapID = self.HouseModule:GetCurrentZoneIDAndMapID()
  if PlayerMapID ~= HouseZoneData.MapID then
    self.WidgetBP.Img_CurrentlyArea:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local NearestZoneID = self.HouseModule:GetNearestZoneIDInSubRegion(HouseZoneData.MapID)
  local bIsNearest = NearestZoneID == self.ZoneID
  self.WidgetBP.Img_CurrentlyArea:SetVisibility(bIsNearest and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_AreaInfo:RegisterDelegateEvent()
  self:UnregisterDelegateEvent()
  if not self.WidgetBP or not self.WidgetBP.IrregularButton then
    return
  end
  self.ButtonDelegateEvents = {
    OnClicked = _SP.DelegateEntry:RegisterCPPDelegate_Color(self.WidgetBP.IrregularButton.OnClicked, self, self.OnBtnClicked),
    OnPressed = _SP.DelegateEntry:RegisterCPPDelegate_Color(self.WidgetBP.IrregularButton.OnPressed, self, self.OnPlayBtnAnimation, true, "Pressed"),
    OnReleased = _SP.DelegateEntry:RegisterCPPDelegate_Color(self.WidgetBP.IrregularButton.OnReleased, self, self.OnPlayBtnAnimation, false, "Pressed"),
    OnHovered = _SP.DelegateEntry:RegisterCPPDelegate_Color(self.WidgetBP.IrregularButton.OnHovered, self, self.OnPlayBtnAnimation, true, "Hovered"),
    OnUnHovered = _SP.DelegateEntry:RegisterCPPDelegate_Color(self.WidgetBP.IrregularButton.OnUnhovered, self, self.OnPlayBtnAnimation, false, "Hovered")
  }
end

function c_UMG_RealtySystem_AreaInfo:UnregisterDelegateEvent()
  for _, DeleID in pairs(self.ButtonDelegateEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DeleID)
  end
  self.ButtonDelegateEvents = {}
end

function c_UMG_RealtySystem_AreaInfo:OnBtnClicked(DelegateID, PixelColor)
  if not PixelColor then
    return
  end
  local AreaIndex = self:GetAreaIndexByMaskColor(PixelColor)
  if 1 ~= AreaIndex then
    return
  end
  local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(self.ZoneID)
  if not HouseZoneData then
    return
  end
  local bIsUnlocked = self.RealtyMainUI:IsZoneUnlocked(self.ZoneID)
  if bIsUnlocked then
    local CurrZoneID = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
    local AreaIndex = self.RealtyMainUI:GetAreaIndexByZoneID(self.ZoneID)
    local SubRegionID = HouseZoneData.MapID
    self.RealtyMainUI:BroadcastZoneSwitchEvent(CurrZoneID, AreaIndex, SubRegionID)
    self.ViewModel:CloseWidget("UMG_RealtySystem_SwitchArea")
  elseif self.Popup then
    self.Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.ZoneLocked)
  end
end

function c_UMG_RealtySystem_AreaInfo:OnPlayBtnAnimation(DelegateID, PixelColor, bIsForward, AnimationName)
  if not PixelColor then
    return
  end
  local AreaIndex = self:GetAreaIndexByMaskColor(PixelColor)
  if 1 ~= AreaIndex then
    return
  end
  if self.WidgetBP and self.WidgetBP[AnimationName] then
    self.WidgetBP:PlayAnimation(self.WidgetBP[AnimationName], 0, 1, bIsForward and UE.EUMGSequencePlayMode.Forward or UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_RealtySystem_AreaInfo:GetAreaIndexByMaskColor(PixelColor)
  if not PixelColor then
    return 0
  end
  if PixelColor.A < 125 then
    return 0
  end
  local rState = PixelColor.R > 128 and "1" or "0"
  local gState = PixelColor.G > 128 and "1" or "0"
  local bState = PixelColor.B > 128 and "1" or "0"
  local stateKey = rState .. gState .. bState
  local ZoneMap = {
    ["111"] = 0,
    ["100"] = 1,
    ["010"] = 2,
    ["110"] = 3,
    ["001"] = 4,
    ["101"] = 5,
    ["011"] = 6,
    ["000"] = 7
  }
  return ZoneMap[stateKey] or 0
end

function c_UMG_RealtySystem_AreaInfo:BindEvent_Btn_Temp_OnClicked()
  local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(self.ZoneID)
  if not HouseZoneData then
    return
  end
  local bIsUnlocked = self.RealtyMainUI:IsZoneUnlocked(self.ZoneID)
  if bIsUnlocked then
    local CurrZoneID = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
    local AreaIndex = self.RealtyMainUI:GetAreaIndexByZoneID(self.ZoneID)
    local SubRegionID = HouseZoneData.MapID
    self.RealtyMainUI:BroadcastZoneSwitchEvent(CurrZoneID, AreaIndex, SubRegionID)
    self.ViewModel:CloseWidget("UMG_RealtySystem_SwitchArea")
  elseif self.Popup then
    self.Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.ZoneLocked)
  end
end

function c_UMG_RealtySystem_AreaInfo:BindEvent_Btn_Temp_OnPressed()
  if self.WidgetBP and self.WidgetBP.Pressed then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Pressed, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
end

function c_UMG_RealtySystem_AreaInfo:BindEvent_Btn_Temp_OnReleased()
  if self.WidgetBP and self.WidgetBP.Pressed then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Pressed, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_RealtySystem_AreaInfo:BindEvent_Btn_Temp_OnHovered()
  if self.WidgetBP and self.WidgetBP.Hovered then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Hovered, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
end

function c_UMG_RealtySystem_AreaInfo:BindEvent_Btn_Temp_OnUnhovered()
  if self.WidgetBP and self.WidgetBP.Hovered then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Hovered, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

return c_UMG_RealtySystem_AreaInfo
