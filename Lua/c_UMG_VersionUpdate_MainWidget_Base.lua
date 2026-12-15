local c_UMG_VersionUpdate_MainWidget_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VersionUpdate_MainWidget_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HotUpdatePercentText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HotUpdatePercentDetail = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HotUpdatePercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Render = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMGDownLoadText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Txt_Item_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_PreDownloadBack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_PreDownloadBack_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_LimitAge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_VersionUpdate_MainWidget_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_VersionUpdate_MainWidget_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:OnShow Please override this function on Controller")
end

function c_UMG_VersionUpdate_MainWidget_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:OnHidden Please override this function on Controller")
end

function c_UMG_VersionUpdate_MainWidget_Base:BindEvent_AwakeAuthLogin_OnClicked()
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:BindEvent_AwakeAuthLogin_OnClicked Please override this function on Controller")
end

function c_UMG_VersionUpdate_MainWidget_Base:BindEvent_Button_LimitAge_OnClicked()
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:BindEvent_Button_LimitAge_OnClicked Please override this function on Controller")
end

function c_UMG_VersionUpdate_MainWidget_Base:BindEvent_Btn_ClearPSO_Btn_Item_OnClicked()
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:BindEvent_Btn_ClearPSO_Btn_Item_OnClicked Please override this function on Controller")
end

function c_UMG_VersionUpdate_MainWidget_Base:BindEvent_Btn_PreDownloadBack_OnClicked()
  _SP.Logger.LogWarn("c_UMG_VersionUpdate_MainWidget_Base:BindEvent_Btn_PreDownloadBack_OnClicked Please override this function on Controller")
end

return c_UMG_VersionUpdate_MainWidget_Base
