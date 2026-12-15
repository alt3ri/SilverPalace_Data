local c_UMG_Common_Top_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Top_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_Common_Top_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Top_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Top_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Top_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Top_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Top_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Top_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Top_Base:BindEvent_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Top_Base:BindEvent_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Common_Top_Base
