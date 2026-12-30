import { FormEvent, useEffect, useState } from 'react'
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome'
import { faEye, faEyeSlash } from '@fortawesome/free-solid-svg-icons'
import { api } from '../api/client'
import { API_ENDPOINTS } from '../api/endpoints'
import { Modal } from '../common/Modal'
import { AlertBanner } from '../common/AlertBanner'
import { useToast } from '../common/Toast'

interface ChangePasswordModalProps {
  open: boolean
  userMasterId: number
  userName?: string
  onClose: () => void
}

export function ChangePasswordModal({
  open,
  userMasterId,
  userName = '',
  onClose,
}: ChangePasswordModalProps) {
  const toast = useToast()
  const [oldPassword, setOldPassword] = useState('')
  const [newPassword, setNewPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [showOld, setShowOld] = useState(false)
  const [showNew, setShowNew] = useState(false)
  const [showConfirm, setShowConfirm] = useState(false)
  const [pwMsg, setPwMsg] = useState<{ type: 'success' | 'error'; message: string } | null>(null)
  const [pwSaving, setPwSaving] = useState(false)

  useEffect(() => {
    if (open) {
      setOldPassword('')
      setNewPassword('')
      setConfirmPassword('')
      setShowOld(false)
      setShowNew(false)
      setShowConfirm(false)
      setPwMsg(null)
    }
  }, [open])

  const handleChangePassword = async (e: FormEvent) => {
    e.preventDefault()
    if (!oldPassword.trim()) {
      setPwMsg({ type: 'error', message: 'Please enter old password.' })
      return
    }
    if (!newPassword.trim()) {
      setPwMsg({ type: 'error', message: 'Please enter new password.' })
      return
    }
    if (oldPassword === newPassword) {
      setPwMsg({ type: 'error', message: 'New password must be different from old password.' })
      return
    }
    if (!confirmPassword.trim()) {
      setPwMsg({ type: 'error', message: 'Please enter confirm password.' })
      return
    }
    if (newPassword !== confirmPassword) {
      setPwMsg({ type: 'error', message: 'New password and confirm password do not match.' })
      return
    }

    setPwSaving(true)
    setPwMsg(null)
    try {
      const res = await api.post(API_ENDPOINTS.AUTH_CHANGE_PASSWORD, {
        userMasterId,
        oldPassword,
        newPassword,
      })
      const msg = (res.message || '').trim().toUpperCase()
      if (res.code === 200 && msg === 'SUCCESS') {
        toast.success('Password updated successfully.')
        setOldPassword('')
        setNewPassword('')
        setConfirmPassword('')
        onClose()
      } else if (msg === 'PASSWORDNOTMATCH') {
        setPwMsg({ type: 'error', message: 'Old password is incorrect.' })
      } else if (msg === 'USERNOTEXIST') {
        setPwMsg({ type: 'error', message: 'User not found.' })
      } else if (msg === 'NOTSUCCESS') {
        setPwMsg({ type: 'error', message: 'Failed to update password.' })
      } else {
        setPwMsg({ type: 'error', message: res.message || 'Failed to update password.' })
      }
    } catch {
      setPwMsg({ type: 'error', message: 'Unable to reach server. Please try again.' })
    } finally {
      setPwSaving(false)
    }
  }

  return (
    <Modal open={open} title="Change Password" onClose={onClose} maxWidth="max-w-md">
      <form onSubmit={handleChangePassword} autoComplete="off" noValidate className="space-y-3">
        {pwMsg && <AlertBanner type={pwMsg.type} message={pwMsg.message} />}

        <div>
          <label className="wms-label">User Name</label>
          <input
            type="text"
            value={userName}
            disabled
            readOnly
            className="wms-input"
          />
        </div>

        <div>
          <label className="wms-label">
            Old Password <span className="text-rose-500">*</span>
          </label>
          <div className="relative">
            <input
              type={showOld ? 'text' : 'password'}
              name="wms_old_pw"
              autoComplete="new-password"
              required
              autoFocus
              value={oldPassword}
              onChange={(e) => {
                setOldPassword(e.target.value)
                if (pwMsg) setPwMsg(null)
              }}
              className="wms-input pr-9"
              placeholder="Enter old password"
            />
            <button
              type="button"
              tabIndex={-1}
              aria-label={showOld ? 'Hide old password' : 'Show old password'}
              onClick={() => setShowOld((s) => !s)}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 rounded p-1 text-slate-400 outline-none transition hover:text-slate-700 focus-visible:ring-2 focus-visible:ring-brand-500/30 dark:hover:text-slate-200"
            >
              <FontAwesomeIcon icon={showOld ? faEyeSlash : faEye} className="text-xs" />
            </button>
          </div>
        </div>

        <div>
          <label className="wms-label">
            New Password <span className="text-rose-500">*</span>
          </label>
          <div className="relative">
            <input
              type={showNew ? 'text' : 'password'}
              name="wms_new_pw"
              autoComplete="new-password"
              required
              value={newPassword}
              onChange={(e) => {
                setNewPassword(e.target.value)
                if (pwMsg) setPwMsg(null)
              }}
              className="wms-input pr-9"
              placeholder="Enter new password"
            />
            <button
              type="button"
              tabIndex={-1}
              aria-label={showNew ? 'Hide new password' : 'Show new password'}
              onClick={() => setShowNew((s) => !s)}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 rounded p-1 text-slate-400 outline-none transition hover:text-slate-700 focus-visible:ring-2 focus-visible:ring-brand-500/30 dark:hover:text-slate-200"
            >
              <FontAwesomeIcon icon={showNew ? faEyeSlash : faEye} className="text-xs" />
            </button>
          </div>
        </div>

        <div>
          <label className="wms-label">
            Confirm Password <span className="text-rose-500">*</span>
          </label>
          <div className="relative">
            <input
              type={showConfirm ? 'text' : 'password'}
              name="wms_confirm_pw"
              autoComplete="new-password"
              required
              value={confirmPassword}
              onChange={(e) => {
                setConfirmPassword(e.target.value)
                if (pwMsg) setPwMsg(null)
              }}
              className="wms-input pr-9"
              placeholder="Re-enter new password"
            />
            <button
              type="button"
              tabIndex={-1}
              aria-label={showConfirm ? 'Hide confirm password' : 'Show confirm password'}
              onClick={() => setShowConfirm((s) => !s)}
              className="absolute right-2.5 top-1/2 -translate-y-1/2 rounded p-1 text-slate-400 outline-none transition hover:text-slate-700 focus-visible:ring-2 focus-visible:ring-brand-500/30 dark:hover:text-slate-200"
            >
              <FontAwesomeIcon icon={showConfirm ? faEyeSlash : faEye} className="text-xs" />
            </button>
          </div>
        </div>

        <div className="flex justify-end gap-2 pt-2">
          <button type="button" onClick={onClose} className="wms-btn-secondary">
            Cancel
          </button>
          <button
            type="submit"
            disabled={pwSaving}
            className="wms-btn-primary"
          >
            {pwSaving ? 'Saving...' : 'Save'}
          </button>
        </div>
      </form>
    </Modal>
  )
}
