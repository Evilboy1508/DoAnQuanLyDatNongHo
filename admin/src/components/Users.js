import React, { useState, useEffect } from 'react';
import { fetchUsers } from '../services/api';

function Users() {
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    fetchUsers()
      .then((data) => setUsers(data))
      .catch((err) => setError(`Lỗi: ${err.message}`))
      .finally(() => setLoading(false));
  }, []);

  if (loading) return <p className="text-center text-gray-600">Đang tải...</p>;
  if (error) return <p className="text-center text-red-600">{error}</p>;

  return (
    <div>
      <h1 className="text-2xl font-bold mb-4">Danh Sách Người Dùng</h1>
      <ul className="space-y-2">
        {users.map((user) => (
          <li key={user.id} className="border rounded-lg p-2 shadow">
            {user.name} (ID: {user.id})
          </li>
        ))}
      </ul>
    </div>
  );
}

export default Users;