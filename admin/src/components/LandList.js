import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { fetchLands } from '../services/api';

function LandList() {
  const [lands, setLands] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    fetchLands()
      .then((data) => setLands(data))
      .catch((err) => setError(`Lỗi: ${err.message}`))
      .finally(() => setLoading(false));
  }, []);

  if (loading) return <p className="text-center text-gray-600">Đang tải...</p>;
  if (error) return <p className="text-center text-red-600">{error}</p>;

  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Danh Sách Yêu Cầu Vùng Đất</h1>
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
        {lands.map((land) => (
          <div key={land.id} className="border rounded-lg p-4 shadow hover:shadow-lg">
            <h2 className="text-lg font-semibold">{land.region_name || land.name || 'Chưa có tên'}</h2>
            <p>Diện tích: {land.area?.toFixed(2) || 0} m²</p>
            <p>Trạng thái: {land.status}</p>
            <Link
              to={`/land/${land.id}`}
              className="mt-2 inline-block bg-blue-500 text-white px-4 py-2 rounded hover:bg-blue-600"
            >
              Xem Chi Tiết
            </Link>
          </div>
        ))}
      </div>
    </div>
  );
}

export default LandList;
