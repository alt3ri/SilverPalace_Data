local c_UMG_BW_WPUI_Settlement_Bless_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Settlement_Bless_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement_Bless_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_WPUI_Settlement_Bless_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement_Bless_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_WPUI_Settlement_Bless_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement_Bless_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_WPUI_Settlement_Bless_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement_Bless_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_WPUI_Settlement_Bless_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BW_WPUI_Settlement_Bless_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_BW_WPUI_Settlement_Bless_Base
