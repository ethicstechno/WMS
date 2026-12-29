import React, { Suspense, lazy } from 'react'
import { Navigate, Route, Routes, useLocation } from 'react-router-dom'
import { NotFoundPage } from '../common/NotFoundPage'
import {
  AppShellSkeleton,
  DashboardSkeleton,
  FormSkeleton,
  PageSkeleton,
} from '../common/WmsSkeleton'
import { useAuth } from '../contexts/AuthContext'
import { AppLayout } from '../app/AppLayout'
import { LoginPage } from '../modules/auth/LoginPage'
import { DashboardPage } from '../modules/dashboard/DashboardPage'

// Lazy-loaded routes for fast initial bundle & code splitting
const LocationsPage = lazy(() => import('../modules/masters/locations/LocationsPage').then((m) => ({ default: m.LocationsPage })))
const LocationEditPage = lazy(() => import('../modules/masters/locations/LocationEditPage').then((m) => ({ default: m.LocationEditPage })))
const PalletsPage = lazy(() => import('../modules/masters/pallets/PalletsPage').then((m) => ({ default: m.PalletsPage })))
const PalletEditPage = lazy(() => import('../modules/masters/pallets/PalletEditPage').then((m) => ({ default: m.PalletEditPage })))
const UserRolesPage = lazy(() => import('../modules/masters/user-roles/UserRolesPage').then((m) => ({ default: m.UserRolesPage })))
const UserRoleEditPage = lazy(() => import('../modules/masters/user-roles/UserRoleEditPage').then((m) => ({ default: m.UserRoleEditPage })))
const UsersPage = lazy(() => import('../modules/masters/users/UsersPage').then((m) => ({ default: m.UsersPage })))
const UserEditPage = lazy(() => import('../modules/masters/users/UserEditPage').then((m) => ({ default: m.UserEditPage })))
const QrCodePage = lazy(() => import('../modules/qrcode/QrCodePage').then((m) => ({ default: m.QrCodePage })))

const StockReceiptsPage = lazy(() => import('../modules/transactions/stock-receipts/StockReceiptsPage').then((m) => ({ default: m.StockReceiptsPage })))
const StockReceiptEditPage = lazy(() => import('../modules/transactions/stock-receipts/StockReceiptEditPage').then((m) => ({ default: m.StockReceiptEditPage })))
const LocationTransfersPage = lazy(() => import('../modules/transactions/location-transfers/LocationTransfersPage').then((m) => ({ default: m.LocationTransfersPage })))
const LocationTransferEditPage = lazy(() => import('../modules/transactions/location-transfers/LocationTransferEditPage').then((m) => ({ default: m.LocationTransferEditPage })))
const PalletTransfersPage = lazy(() => import('../modules/transactions/pallet-transfers/PalletTransfersPage').then((m) => ({ default: m.PalletTransfersPage })))
const PalletTransferEditPage = lazy(() => import('../modules/transactions/pallet-transfers/PalletTransferEditPage').then((m) => ({ default: m.PalletTransferEditPage })))
const ItemConvertsPage = lazy(() => import('../modules/transactions/item-converts/ItemConvertsPage').then((m) => ({ default: m.ItemConvertsPage })))
const ItemConvertEditPage = lazy(() => import('../modules/transactions/item-converts/ItemConvertEditPage').then((m) => ({ default: m.ItemConvertEditPage })))
const MaterialLoadingsPage = lazy(() => import('../modules/transactions/material-loadings/MaterialLoadingsPage').then((m) => ({ default: m.MaterialLoadingsPage })))
const MaterialLoadingEditPage = lazy(() => import('../modules/transactions/material-loadings/MaterialLoadingEditPage').then((m) => ({ default: m.MaterialLoadingEditPage })))
const ProdRecAtJobWorkersPage = lazy(() => import('../modules/transactions/prod-rec-job-workers/ProdRecAtJobWorkersPage').then((m) => ({ default: m.ProdRecAtJobWorkersPage })))
const ProdRecAtJobWorkerEditPage = lazy(() => import('../modules/transactions/prod-rec-job-workers/ProdRecAtJobWorkerEditPage').then((m) => ({ default: m.ProdRecAtJobWorkerEditPage })))
const ItemConvertPrajwPage = lazy(() => import('../modules/transactions/item-convert-prajw/ItemConvertPrajwPage').then((m) => ({ default: m.ItemConvertPrajwPage })))
const ItemConvertPrajwEditPage = lazy(() => import('../modules/transactions/item-convert-prajw/ItemConvertPrajwEditPage').then((m) => ({ default: m.ItemConvertPrajwEditPage })))

const ReportsPage = lazy(() => import('../modules/reports/ReportsPage').then((m) => ({ default: m.ReportsPage })))
const ReportUpdatePage = lazy(() => import('../modules/reports/ReportUpdatePage').then((m) => ({ default: m.ReportUpdatePage })))

const formOnlyFallback = <FormSkeleton fields={6} />
const formWithTableFallback = <FormSkeleton fields={8} showTable tableColumns={6} tableRows={6} />

function getRouteSkeleton(pathname: string): React.ReactNode {
  if (pathname === '/' || pathname === '') return <DashboardSkeleton />
  if (
    /^\/masters\/(locations|pallets|users)\/(new|\d+)$/i.test(pathname) ||
    /^\/qr-code$/i.test(pathname)
  ) {
    return formOnlyFallback
  }
  if (
    /^\/masters\/user-roles\/(new|\d+)$/i.test(pathname) ||
    /^\/transactions\/[^/]+\/(new|\d+)$/i.test(pathname) ||
    /^\/reports\/update\//i.test(pathname)
  ) {
    return formWithTableFallback
  }
  return <PageSkeleton />
}

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const { isAuthenticated, loading } = useAuth()
  const { pathname } = useLocation()

  if (loading) {
    return <AppShellSkeleton>{getRouteSkeleton(pathname)}</AppShellSkeleton>
  }

  return isAuthenticated ? <>{children}</> : <Navigate to="/login" replace />
}

const wrap = (node: React.ReactNode, fallback: React.ReactNode = <PageSkeleton />) => (
  <Suspense fallback={fallback}>{node}</Suspense>
)

export function AppRoutes() {
  return (
    <Routes>
      <Route path="/login" element={<LoginPage />} />

      <Route
        path="/"
        element={
          <ProtectedRoute>
            <AppLayout />
          </ProtectedRoute>
        }
      >
        <Route index element={<DashboardPage />} />

        {/* Masters */}
        <Route path="masters/user-roles" element={wrap(<UserRolesPage />)} />
        <Route path="masters/user-roles/new" element={wrap(<UserRoleEditPage />, formWithTableFallback)} />
        <Route path="masters/user-roles/:id" element={wrap(<UserRoleEditPage />, formWithTableFallback)} />
        <Route path="masters/users" element={wrap(<UsersPage />)} />
        <Route path="masters/users/new" element={wrap(<UserEditPage />, formOnlyFallback)} />
        <Route path="masters/users/:id" element={wrap(<UserEditPage />, formOnlyFallback)} />
        <Route path="masters/locations" element={wrap(<LocationsPage />)} />
        <Route path="masters/locations/new" element={wrap(<LocationEditPage />, formOnlyFallback)} />
        <Route path="masters/locations/:id" element={wrap(<LocationEditPage />, formOnlyFallback)} />
        <Route path="masters/pallets" element={wrap(<PalletsPage />)} />
        <Route path="masters/pallets/new" element={wrap(<PalletEditPage />, formOnlyFallback)} />
        <Route path="masters/pallets/:id" element={wrap(<PalletEditPage />, formOnlyFallback)} />

        {/* Transactions */}
        <Route path="transactions/stock-receipts" element={wrap(<StockReceiptsPage />)} />
        <Route path="transactions/stock-receipts/new" element={wrap(<StockReceiptEditPage />, formWithTableFallback)} />
        <Route path="transactions/stock-receipts/:id" element={wrap(<StockReceiptEditPage />, formWithTableFallback)} />
        <Route path="transactions/location-transfers" element={wrap(<LocationTransfersPage />)} />
        <Route path="transactions/location-transfers/new" element={wrap(<LocationTransferEditPage />, formWithTableFallback)} />
        <Route path="transactions/location-transfers/:id" element={wrap(<LocationTransferEditPage />, formWithTableFallback)} />
        <Route path="transactions/pallet-transfers" element={wrap(<PalletTransfersPage />)} />
        <Route path="transactions/pallet-transfers/new" element={wrap(<PalletTransferEditPage />, formWithTableFallback)} />
        <Route path="transactions/pallet-transfers/:id" element={wrap(<PalletTransferEditPage />, formWithTableFallback)} />
        <Route path="transactions/item-converts" element={wrap(<ItemConvertsPage />)} />
        <Route path="transactions/item-converts/new" element={wrap(<ItemConvertEditPage />, formWithTableFallback)} />
        <Route path="transactions/item-converts/:id" element={wrap(<ItemConvertEditPage />, formWithTableFallback)} />
        <Route path="transactions/material-loadings" element={wrap(<MaterialLoadingsPage />)} />
        <Route path="transactions/material-loadings/new" element={wrap(<MaterialLoadingEditPage />, formWithTableFallback)} />
        <Route path="transactions/material-loadings/:id" element={wrap(<MaterialLoadingEditPage />, formWithTableFallback)} />
        <Route path="transactions/prod-rec-job-workers" element={wrap(<ProdRecAtJobWorkersPage />)} />
        <Route path="transactions/prod-rec-job-workers/new" element={wrap(<ProdRecAtJobWorkerEditPage />, formWithTableFallback)} />
        <Route path="transactions/prod-rec-job-workers/:id" element={wrap(<ProdRecAtJobWorkerEditPage />, formWithTableFallback)} />
        <Route path="transactions/item-convert-prajw" element={wrap(<ItemConvertPrajwPage />)} />
        <Route path="transactions/item-convert-prajw/new" element={wrap(<ItemConvertPrajwEditPage />, formWithTableFallback)} />
        <Route path="transactions/item-convert-prajw/:id" element={wrap(<ItemConvertPrajwEditPage />, formWithTableFallback)} />

        {/* Reports & Utilities */}
        <Route path="reports/:type" element={wrap(<ReportsPage />)} />
        <Route path="reports/update/:type/:table/:id" element={wrap(<ReportUpdatePage />, formWithTableFallback)} />
        <Route path="qr-code" element={wrap(<QrCodePage />, formOnlyFallback)} />
      </Route>

      <Route path="*" element={<NotFoundPage />} />
    </Routes>
  )
}
