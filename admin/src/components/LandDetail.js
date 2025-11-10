import React, { useState, useEffect } from 'react';
import { useParams, Link } from 'react-router-dom';
import PropTypes from 'prop-types'; // Thêm dòng này để khai báo prop types
import { fetchLandById, updateLandStatus } from '../services/api';

function LandDetail({ isAdmin }) {
  const { id } = useParams();
  const [land, setLand] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [updating, setUpdating] = useState(false);

  useEffect(() => {
    // Kiểm tra id trước khi gọi API
    if (!id || typeof id !== 'string' || !/^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/.test(id)) {
      setError('ID không hợp lệ, phải là UUID.');
      setLoading(false);
      return;
    }

    setLoading(true);
    fetchLandById(id)
      .then(data => {
        setLand(data);
        setError(null);
      })
      .catch(err => {
        if (err.response?.status === 404) {
          setError('Vùng đất không tồn tại.');
        } else {
          setError(`Lỗi khác: ${err.response?.data?.message || err.message}`);
        }
      })
      .finally(() => setLoading(false));
  }, [id]);

  const handleUpdateStatus = async (newStatus) => {
    if (!window.confirm(`Bạn có chắc muốn đổi trạng thái thành "${newStatus}" không?`)) return;

    if (!id || !/^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$/.test(id)) {
      alert('ID không hợp lệ, không thể cập nhật.');
      return;
    }

    try {
      setUpdating(true);
      await updateLandStatus(id, newStatus);
      setLand(prev => ({ ...prev, status: newStatus }));
      alert(`Cập nhật trạng thái thành công: ${newStatus}`);
    } catch (error) {
      alert(`Cập nhật thất bại: ${error.response?.data?.message || error.message}`);
    } finally {
      setUpdating(false);
    }
  };

  if (loading) return <p className="text-center text-gray-600">Đang tải...</p>;
  if (error) return <p className="text-center text-red-600">{error}</p>;
  if (!land) return <p className="text-center text-gray-600">Không tìm thấy vùng đất.</p>;

  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Chi Tiết Yêu Cầu Vùng Đất</h1>
      <div className="border rounded-lg p-4 shadow">
        <p><strong>Tên vùng:</strong> {land.region_name || land.name || 'Chưa có tên'}</p>
        <p><strong>Diện tích:</strong> {land.area?.toFixed(2) || 0} m²</p>
        <p><strong>Trạng thái:</strong> {land.status}</p>
        <p><strong>Người dùng:</strong> {land.user_id || 'Chưa rõ'}</p>
        <p><strong>Loại rừng:</strong> {land.forest_type || 'Chưa rõ'}</p>
        <p><strong>Ngày tạo:</strong> {new Date(land.created_at).toLocaleDateString()}</p>
      </div>

      {isAdmin && (
        <div className="mt-4 space-x-4">
          <button
            disabled={updating || land.status === 'approved'}
            onClick={() => handleUpdateStatus('approved')}
            className="bg-green-600 text-white px-4 py-2 rounded hover:bg-green-700 disabled:opacity-50"
          >
            Phê duyệt
          </button>
          <button
            disabled={updating || land.status === 'rejected'}
            onClick={() => handleUpdateStatus('rejected')}
            className="bg-red-600 text-white px-4 py-2 rounded hover:bg-red-700 disabled:opacity-50"
          >
            Từ chối
          </button>
        </div>
      )}

      <Link to="/lands" className="mt-4 inline-block bg-gray-500 text-white px-4 py-2 rounded hover:bg-gray-600">
        Quay lại
      </Link>
    </div>
  );
}

// Thêm PropTypes để ESLint không báo lỗi
LandDetail.propTypes = {
  isAdmin: PropTypes.bool, // isAdmin là boolean, không bắt buộc
};

export default LandDetail;