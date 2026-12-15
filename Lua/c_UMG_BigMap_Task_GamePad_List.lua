local c_UMG_BigMap_Task_GamePad_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Task_GamePad_List:OnInitialize()
  self.BigMapSys = self.ParentSubModule.SubSystems.BigMap
  self.EntryInitializedBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FallView_List.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.EntryReleasedBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FallView_List.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.BindTable = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_BigMap_Task_GamePad_List:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryInitializedBindID)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryReleasedBindID)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BigMap_Task_GamePad_List:OnShow()
  self.MapViewMgr = self.BigMapSys:GetMapViewMgr()
  self.TrackTagList = self.MapViewMgr:GetTrackTagList()
  self.BigMapSys.LowLayerCloseEvent:ExecuteIfBind()
  self.WidgetBP.FallView_List:BP_SetListItems(#self.TrackTagList + 1)
  if self.BigMapSys and self.BigMapSys.GamepadTrackListShowChangedEvent then
    self.BigMapSys.GamepadTrackListShowChangedEvent:Broadcast(true)
  end
end

function c_UMG_BigMap_Task_GamePad_List:OnEntryInitialized(DelegateID, itemIndex, item)
  local bindIndex = itemIndex + 1
  if self.BindTable[bindIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTable[bindIndex])
  end
  if not item then
    return
  end
  if not item.Panel_Select then
    _SP.Logger.LogWarn("c_UMG_BigMap_Task_GamePad_List:OnEntryInitialized item.Panel_Select is nil")
    return
  end
  item.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  if 0 == itemIndex then
    item.TextBlock_Action:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010500156))
    local IconPath = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_BigWorld/BW_SmallMap/MiniMap/UPData/img_map_zhizhen.img_map_zhizhen"
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, item, "Image_Icon")
    self.BindTable[bindIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(item.Status_Button.OnClicked, self, self.OnClickPlayer)
    return
  end
  local index = itemIndex
  local itemData = self.TrackTagList[index]
  if not itemData or not itemData.TagInfo then
    return
  end
  local TagInfo = self.MapViewMgr:GetTrackTagWidget(itemData.TagInfo.TagType, itemData.TagInfo.TagID)
  item.TextBlock_Action:SetText(self.BigMapSys:GetTagName(itemData.TagInfo.TagType, itemData.TagInfo.TagID))
  local IconState = TagInfo and TagInfo.IconState
  if IconState then
    self.IconLoader:LoadIcon(IconState:GetIconPath(), self, self.OnLoadIcon, item, "Image_Icon", "BigWorld")
  else
    self.IconLoader:LoadIcon(itemData.TagInfo.IconPath, self, self.OnLoadIcon, item, "Image_Icon", "BigWorld")
  end
  local TagWidget = TagInfo and TagInfo.Widget or nil
  self.BindTable[bindIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(item.Status_Button.OnClicked, self, self.OnClickTask, TagWidget, itemData.TagInfo.TagType, itemData.TagInfo.TagID)
end

function c_UMG_BigMap_Task_GamePad_List:OnEntryReleased(DelegateID, itemIndex, item)
  local bindIndex = itemIndex + 1
  if self.BindTable[bindIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTable[bindIndex])
    self.BindTable[bindIndex] = nil
  end
end

function c_UMG_BigMap_Task_GamePad_List:OnClickPlayer()
  self.BigMapSys:CloseTaskGamePadList()
  self.BigMapSys.PlayerClickEvent:ExecuteIfBind()
end

function c_UMG_BigMap_Task_GamePad_List:OnClickTask(id, TagWidget, TagType, TagID)
  self.BigMapSys:CloseTaskGamePadList()
  self.MapViewMgr:TrackTagOnClick(id, TagWidget, TagType, TagID)
end

function c_UMG_BigMap_Task_GamePad_List:OnLoadIcon(IconObject, ImgWidget, ImgWidgetIconName)
  local ShowImage = ImgWidget[ImgWidgetIconName]
  ShowImage:SetBrushFromTexture(IconObject, false)
end

function c_UMG_BigMap_Task_GamePad_List:ClearBindTable()
  for i, v in pairs(self.BindTable) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTable = {}
end

function c_UMG_BigMap_Task_GamePad_List:OnHidden()
  self.BigMapSys.LowLayerOpenEvent:ExecuteIfBind()
  if self.BigMapSys and self.BigMapSys.GamepadTrackListShowChangedEvent then
    self.BigMapSys.GamepadTrackListShowChangedEvent:Broadcast(false)
  end
end

function c_UMG_BigMap_Task_GamePad_List:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self.ParentSubModule.SubSystems.BigMap:CloseTaskGamePadList()
    return true
  end
  return true
end

return c_UMG_BigMap_Task_GamePad_List
