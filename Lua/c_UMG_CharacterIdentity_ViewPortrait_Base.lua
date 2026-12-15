local c_UMG_CharacterIdentity_ViewPortrait_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterIdentity_ViewPortrait_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TopOnlyCloseBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_UI_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_OnlyOne_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ol_ScaleBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Previous_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Next_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClicktoZoom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScaleBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharIdentity_PortraitItem_Btn_Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_TopOnlyCloseBar_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_TopOnlyCloseBar_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_Previous_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_Previous_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_Next_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_Next_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_ZoomIn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_ZoomIn_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_ClicktoZoom_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_Btn_ClicktoZoom_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_CharIdentity_PortraitItem_Btn_Reset_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_ViewPortrait_Base:BindEvent_CharIdentity_PortraitItem_Btn_Reset_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterIdentity_ViewPortrait_Base
