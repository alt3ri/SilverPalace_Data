local c_UMG_ObserverNPC_MobileButton_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ObserverNPC_MobileButton_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_LeftButton_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GenericTouchWidget_LT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_RightButton_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GenericTouchWidget_RT_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Zoom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Zoom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_ObserverNPC_MobileButton_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ObserverNPC_MobileButton_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ObserverNPC_MobileButton_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ObserverNPC_MobileButton_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ObserverNPC_MobileButton_Base:OnShow Please override this function on Controller")
end

function c_UMG_ObserverNPC_MobileButton_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ObserverNPC_MobileButton_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ObserverNPC_MobileButton_Base:BindEvent_Button_Zoom_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ObserverNPC_MobileButton_Base:BindEvent_Button_Zoom_OnPressed Please override this function on Controller")
end

function c_UMG_ObserverNPC_MobileButton_Base:BindEvent_Button_Zoom_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ObserverNPC_MobileButton_Base:BindEvent_Button_Zoom_OnReleased Please override this function on Controller")
end

return c_UMG_ObserverNPC_MobileButton_Base
