import React, { useState, useEffect } from 'react';
import { fetchLands, fetchUsers } from '../services/api';

function Dashboard() {
  const [landStats, setLandStats] = useState({ total: 0, pending: 0, approved: 0, rejected: 0 });
  const [userCount, setUserCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchData = async () => {
      try {
        const [lands, users] = await Promise.all([fetchLands(), fetchUsers()]);
        setLandStats({
          total: lands.length,
          pending: lands.filter((land) => land.status === 'pending').length,
          approved: lands.filter((land) => land.status === 'approved').length,
          rejected: lands.filter((land) => land.status === 'rejected').length,
        });
        setUserCount(users.length);
      } catch (err) {
        setError(err.message || 'Không thể tải dữ liệu');
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  if (loading) return <p className="text-center text-gray-600">Đang tải...</p>;
  if (error) return <p className="text-center text-red-600">{error}</p>;

  return (
    <div>
      <h1 className="text-3xl font-bold mb-6">Bảng Điều Khiển</h1>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="bg-white p-4 rounded-lg shadow">
          <h2 className="text-lg font-semibold">Tổng Yêu Cầu</h2>
          <p className="text-2xl">{landStats.total}</p>
        </div>
        <div className="bg-white p-4 rounded-lg shadow">
          <h2 className="text-lg font-semibold">Chờ Xử Lý</h2>
          <p className="text-2xl">{landStats.pending}</p>
        </div>
        <div className="bg-white p-4 rounded-lg shadow">
          <h2 className="text-lg font-semibold">Đã Phê Duyệt</h2>
          <p className="text-2xl">{landStats.approved}</p>
        </div>
        <div className="bg-white p-4 rounded-lg shadow">
          <h2 className="text-lg font-semibold">Đã Từ Chối</h2>
          <p className="text-2xl">{landStats.rejected}</p>
        </div>
        <div className="bg-white p-4 rounded-lg shadow md:col-span-2 lg:col-span-4">
          <h2 className="text-lg font-semibold">Tổng Người Dùng</h2>
          <p className="text-2xl">{userCount}</p>
        </div>
      </div>
    </div>
  );
}

export default Dashboard;