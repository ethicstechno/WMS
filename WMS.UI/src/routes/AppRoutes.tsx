import React, { Suspense, lazy } from 'react'
import { Navigate, Route, Routes, useLocation, useParams } from 'react-router-dom'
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
const PalletsPage = lazy(() => import('../modules/masters/pallets/PalletsPage').then((m) => ({ default: m.PalletsPage })))
const UserRolesPage = lazy(() => import('../modules/masters/user-roles/UserRolesPage').then((m) => ({ default: m.UserRolesPage })))
const UsersPage = lazy(() => import('../modules/masters/users/UsersPage').then((m) => ({ default: m.UsersPage })))
const QrCodePage = lazy(() => import('../modules/qrcode/QrCodePage').then((m) => ({ default: m.QrCodePage })))

const StockReceiptsPage = lazy(() => import('../modules/transactions/stock-receipts/StockReceiptsPage').then((m) => ({ default: m.StockReceiptsPage })))
const LocationTransfersPage = lazy(() => import('../modules/transactions/location-transfers/LocationTransfersPage').then((m) => ({ default: m.LocationTransfersPage })))
const PalletTransfersPage = lazy(() => import('../modules/transactions/pallet-transfers/PalletTransfersPage').then((m) => ({ default: m.PalletTransfersPage })))
const ItemConvertsPage = lazy(() => import('../modules/transactions/item-converts/ItemConvertsPage').then((m) => ({ default: m.ItemConvertsPage })))
const MaterialLoadingsPage = lazy(() => import('../modules/transactions/material-loadings/MaterialLoadingsPage').then((m) => ({ default: m.MaterialLoadingsPage })))
const ProdRecAtJobWorkersPage = lazy(() => import('../modules/transactions/prod-rec-job-workers/ProdRecAtJobWorkersPage').then((m) => ({ default: m.ProdRecAtJobWorkersPage })))
const ItemConvertPrajwPage = lazy(() => import('../modules/transactions/item-convert-prajw/ItemConvertPrajwPage').then((m) => ({ default: m.ItemConvertPrajwPage })))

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

/** Redirects legacy `/:base/:id` URLs to `/:base?id=:id` (preserving `?mode=view` etc.). */
function LegacyRecordRedirect({ basePath }: { basePath: string }) {
  const { id } = useParams<{ id: string }>()
  const { search } = useLocation()
  const params = new URLSearchParams(search)
  if (!id || id === 'new') {
    params.set('add', 'true')
    params.delete('id')
    params.delete('mode')
  } else {
    params.set('id', id)
    params.delete('add')
  }
  return <Navigate to={`${basePath}?${params.toString()}`} replace />
}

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
        <Route path="masters/user-roles/new" element={<LegacyRecordRedirect basePath="/masters/user-roles" />} />
        <Route path="masters/user-roles/:id" element={<LegacyRecordRedirect basePath="/masters/user-roles" />} />
        <Route path="masters/users" element={wrap(<UsersPage />)} />
        <Route path="masters/users/new" element={<LegacyRecordRedirect basePath="/masters/users" />} />
        <Route path="masters/users/:id" element={<LegacyRecordRedirect basePath="/masters/users" />} />
        <Route path="masters/locations" element={wrap(<LocationsPage />)} />
        <Route path="masters/locations/new" element={<LegacyRecordRedirect basePath="/masters/locations" />} />
        <Route path="masters/locations/:id" element={<LegacyRecordRedirect basePath="/masters/locations" />} />
        <Route path="masters/pallets" element={wrap(<PalletsPage />)} />
        <Route path="masters/pallets/new" element={<LegacyRecordRedirect basePath="/masters/pallets" />} />
        <Route path="masters/pallets/:id" element={<LegacyRecordRedirect basePath="/masters/pallets" />} />

        {/* Transactions */}
        <Route path="transactions/stock-receipts" element={wrap(<StockReceiptsPage />)} />
        <Route path="transactions/stock-receipts/new" element={<LegacyRecordRedirect basePath="/transactions/stock-receipts" />} />
        <Route path="transactions/stock-receipts/:id" element={<LegacyRecordRedirect basePath="/transactions/stock-receipts" />} />
        <Route path="transactions/location-transfers" element={wrap(<LocationTransfersPage />)} />
        <Route path="transactions/location-transfers/new" element={<LegacyRecordRedirect basePath="/transactions/location-transfers" />} />
        <Route path="transactions/location-transfers/:id" element={<LegacyRecordRedirect basePath="/transactions/location-transfers" />} />
        <Route path="transactions/pallet-transfers" element={wrap(<PalletTransfersPage />)} />
        <Route path="transactions/pallet-transfers/new" element={<LegacyRecordRedirect basePath="/transactions/pallet-transfers" />} />
        <Route path="transactions/pallet-transfers/:id" element={<LegacyRecordRedirect basePath="/transactions/pallet-transfers" />} />
        <Route path="transactions/item-converts" element={wrap(<ItemConvertsPage />)} />
        <Route path="transactions/item-converts/new" element={<LegacyRecordRedirect basePath="/transactions/item-converts" />} />
        <Route path="transactions/item-converts/:id" element={<LegacyRecordRedirect basePath="/transactions/item-converts" />} />
        <Route path="transactions/material-loadings" element={wrap(<MaterialLoadingsPage />)} />
        <Route path="transactions/material-loadings/new" element={<LegacyRecordRedirect basePath="/transactions/material-loadings" />} />
        <Route path="transactions/material-loadings/:id" element={<LegacyRecordRedirect basePath="/transactions/material-loadings" />} />
        <Route path="transactions/prod-rec-job-workers" element={wrap(<ProdRecAtJobWorkersPage />)} />
        <Route path="transactions/prod-rec-job-workers/new" element={<LegacyRecordRedirect basePath="/transactions/prod-rec-job-workers" />} />
        <Route path="transactions/prod-rec-job-workers/:id" element={<LegacyRecordRedirect basePath="/transactions/prod-rec-job-workers" />} />
        <Route path="transactions/item-convert-prajw" element={wrap(<ItemConvertPrajwPage />)} />
        <Route path="transactions/item-convert-prajw/new" element={<LegacyRecordRedirect basePath="/transactions/item-convert-prajw" />} />
        <Route path="transactions/item-convert-prajw/:id" element={<LegacyRecordRedirect basePath="/transactions/item-convert-prajw" />} />

        {/* Reports & Utilities */}
        <Route path="reports/:type" element={wrap(<ReportsPage />)} />
        <Route path="reports/update/:type/:table/:id" element={wrap(<ReportUpdatePage />, formWithTableFallback)} />
        <Route path="qr-code" element={wrap(<QrCodePage />, formOnlyFallback)} />
      </Route>

      <Route path="*" element={<NotFoundPage />} />
    </Routes>
  )
}
