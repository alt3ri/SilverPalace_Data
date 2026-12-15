local c_UMG_Ashley_LockMark_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Ashley_LockMark_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Ammo_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Ashley_LockMark_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Ashley_LockMark_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Ashley_LockMark_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Ashley_LockMark_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Ashley_LockMark_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Ashley_LockMark_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Ashley_LockMark_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Ashley_LockMark_V2_Base
