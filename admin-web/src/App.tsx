import { Routes, Route, Navigate } from 'react-router-dom';
import Layout from './components/Layout';
import ProtectedRoute from './components/ProtectedRoute';
import Login from './pages/Login';
import Dashboard from './pages/Dashboard';
import Users from './pages/Users';
import Tasks from './pages/Tasks';
import Transactions from './pages/Transactions';
import Withdraws from './pages/Withdraws';
import Reports from './pages/Reports';
import Settings from './pages/Settings';
import Verifications from './pages/Verifications';
import Ratings from './pages/Ratings';

export default function App() {
  return (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route element={<ProtectedRoute />}>
        <Route element={<Layout />}>
          <Route path="/" element={<Dashboard />} />
          <Route path="/verifications" element={<Verifications />} />
          <Route path="/users" element={<Users />} />
          <Route path="/tasks" element={<Tasks />} />
          <Route path="/ratings" element={<Ratings />} />
          <Route path="/transactions" element={<Transactions />} />
          <Route path="/withdraws" element={<Withdraws />} />
          <Route path="/reports" element={<Reports />} />
          <Route path="/settings" element={<Settings />} />
        </Route>
      </Route>
      <Route path="*" element={<Navigate to="/" replace />} />
    </Routes>
  );
}
